//
//  BrowserViewModel.swift
//  Bucketeer
//
//  Created by Marcel R. G. Berger on 22.05.26.
//

import Foundation
import BucketeerCore

struct BreadcrumbCrumb: Hashable, Identifiable {
    var id: String { "\(bucket)/\(prefix)" }
    let label: String
    let bucket: String
    let prefix: String
}

@MainActor
@Observable
final class BrowserViewModel {
    /// Currently focused account. `nil` means no account selected yet.
    var account: S3Account?
    /// Currently focused bucket. `nil` means the content pane shows the
    /// list of buckets for `account`.
    var bucket: String?
    /// Always has a trailing slash (or is empty). Joined with `bucket`
    /// to form the listing scope.
    var prefix: String = ""
    var buckets: [S3Bucket] = []
    var objects: [S3Object] = []
    var continuationToken: String?
    var hasMore: Bool = false
    var isLoading: Bool = false
    var error: BucketeerError?
    var searchText: String = ""
    var selection: Set<String> = []

    var actionError: BucketeerError?
    var isPerformingAction: Bool = false

    private let s3Browser: any S3Browsing
    private let accountStore: any AccountStoring
    private let activityLog: (any ActivityLogging)?
    /// Phase 13.4 — captures a soft-delete copy + metadata before
    /// the actual delete fires.
    var trashCoordinator: TrashCoordinator?
    /// Phase 13.13 — pushes browsed-object metadata into Spotlight
    /// when the user has the opt-in toggle on. Optional so unit
    /// tests don't have to wire it up.
    var spotlightIndexer: SpotlightIndexer?
    /// Called after the user refreshes a bucket listing; `AppContainer`
    /// forwards it to the Finder mount of that bucket.
    var onBucketRefresh: ((_ accountID: UUID, _ bucket: String) async -> Void)?

    /// Monotonically increasing token incremented on every navigation
    /// or refresh. Each async load captures the value at issue time and
    /// only writes results back to state when the token still matches —
    /// fast A/B clicks therefore cannot land stale buckets or objects
    /// for the wrong location.
    private var requestGeneration: UInt64 = 0

    init(
        s3Browser: any S3Browsing,
        accountStore: any AccountStoring,
        activityLog: (any ActivityLogging)? = nil
    ) {
        self.s3Browser = s3Browser
        self.accountStore = accountStore
        self.activityLog = activityLog
    }

    // MARK: - Derived

    var filteredObjects: [S3Object] {
        let needle = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        guard !needle.isEmpty else { return objects }
        return objects.filter { $0.displayName.lowercased().contains(needle) }
    }

    var breadcrumbs: [BreadcrumbCrumb] {
        guard let bucket else { return [] }
        var crumbs: [BreadcrumbCrumb] = [
            BreadcrumbCrumb(label: bucket, bucket: bucket, prefix: "")
        ]
        var cumulative = ""
        for part in prefix.split(separator: "/", omittingEmptySubsequences: true) {
            cumulative += String(part) + "/"
            crumbs.append(BreadcrumbCrumb(label: String(part), bucket: bucket, prefix: cumulative))
        }
        return crumbs
    }

    var canGoUp: Bool { !prefix.isEmpty }

    // MARK: - Navigation

    func clear() {
        bumpGeneration()
        account = nil
        bucket = nil
        prefix = ""
        buckets = []
        objects = []
        continuationToken = nil
        hasMore = false
        searchText = ""
        selection = []
        error = nil
        // Full state reset — an in-flight load is stale after the
        // generation bump and its defer skips isLoading, so reset it
        // here or the spinner sticks forever.
        isLoading = false
    }

    func openAccount(_ account: S3Account) async {
        clear()
        self.account = account
        let token = bumpGeneration()
        await loadBuckets(token: token)
        try? await accountStore.touchLastUsed(id: account.id)
    }

    func openBucket(_ bucketName: String) async {
        self.bucket = bucketName
        self.prefix = ""
        self.selection = []
        self.searchText = ""
        let token = bumpGeneration()
        await loadObjects(reset: true, token: token)
    }

    func openFolder(_ folder: S3Object) async {
        guard folder.isFolder else { return }
        self.prefix = folder.key
        self.selection = []
        let token = bumpGeneration()
        await loadObjects(reset: true, token: token)
    }

    func navigate(to crumb: BreadcrumbCrumb) async {
        self.prefix = crumb.prefix
        self.selection = []
        let token = bumpGeneration()
        await loadObjects(reset: true, token: token)
    }

    func goUp() async {
        guard canGoUp else { return }
        let trimmed = prefix.hasSuffix("/") ? String(prefix.dropLast()) : prefix
        let parts = trimmed.split(separator: "/", omittingEmptySubsequences: false)
        let parent = parts.dropLast().joined(separator: "/")
        self.prefix = parent.isEmpty ? "" : parent + "/"
        self.selection = []
        let token = bumpGeneration()
        await loadObjects(reset: true, token: token)
    }

    // MARK: - Loading

    func refresh() async {
        let token = bumpGeneration()
        if let bucket {
            await loadObjects(reset: true, token: token)
            if let account {
                await onBucketRefresh?(account.id, bucket)
            }
        } else if account != nil {
            await loadBuckets(token: token)
        }
    }

    // MARK: - Object actions

    /// Deletes the listed keys; a folder key (`prefix/`) deletes the
    /// folder with everything in it. After completion the current
    /// listing is refreshed and any selection that referenced removed
    /// keys is cleared. The caller is responsible for confirming with
    /// the user first. `account` and `bucket` are the location captured
    /// when the confirmation started, never the live one.
    func delete(keys: [String], account: S3Account, bucket: String) async {
        guard !keys.isEmpty else { return }
        isPerformingAction = true
        defer { isPerformingAction = false }
        do {
            let fileKeys = keys.filter { !$0.hasSuffix("/") }
            var folders: [FolderOperations.Contents] = []
            for folder in keys where folder.hasSuffix("/") {
                folders.append(try await FolderOperations.contents(
                    of: folder, browser: s3Browser, account: account, bucket: bucket
                ))
            }
            // Phase 13.4 — snapshot the objects into the soft-delete bin
            // BEFORE the provider delete so the cached copy is guaranteed
            // to be the pre-delete bytes. Best-effort; never block on it.
            if let trashCoordinator {
                await trashCoordinator.recordDeletion(
                    account: account,
                    bucket: bucket,
                    keys: fileKeys + folders.flatMap { $0.files.map(\.key) }
                )
            }
            try await s3Browser.delete(account: account, bucket: bucket, keys: fileKeys)
            for folder in folders {
                try await FolderOperations.delete(folder, browser: s3Browser, account: account, bucket: bucket)
            }
            actionError = nil
            for key in keys {
                await record(.delete, status: .success, account: account, bucket: bucket, key: key)
            }
            await refreshIfStillShowing(account: account, bucket: bucket) {
                selection.subtract(keys)
            }
        } catch let error as BucketeerError {
            actionError = error
            for key in keys {
                await record(.delete, status: .failure, account: account, bucket: bucket, key: key,
                             errorMessage: error.errorDescription)
            }
        } catch {
            actionError = .unknown(message: error.localizedDescription)
            for key in keys {
                await record(.delete, status: .failure, account: account, bucket: bucket, key: key,
                             errorMessage: error.localizedDescription)
            }
        }
    }

    /// Rename = server-side copy + delete. Only safe for single keys
    /// (multi-rename has no S3 primitive). 5 GB cap on copy applies
    /// (see S3Service.copy). `account` and `bucket` are captured when the
    /// rename sheet opened.
    func rename(key: String, to newName: String, account: S3Account, bucket: String) async {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.contains("/") else {
            actionError = .unknown(
                message: String(
                    localized: "browser.action.rename.invalidName",
                    defaultValue: "Names cannot be empty or contain slashes."
                )
            )
            return
        }
        // Compose the new key by replacing the last path segment; a
        // folder key keeps its trailing slash.
        let isFolder = key.hasSuffix("/")
        let path = isFolder ? String(key.dropLast()) : key
        let parent: String = {
            guard let lastSlash = path.lastIndex(of: "/") else { return "" }
            return String(path[..<path.index(after: lastSlash)])
        }()
        let newKey = parent + trimmed + (isFolder ? "/" : "")
        guard newKey != key else { return }

        isPerformingAction = true
        defer { isPerformingAction = false }
        if isFolder {
            await renameFolder(key, to: newKey, account: account, bucket: bucket)
            return
        }
        do {
            // Rename is copy + delete: create-only, so an object under the
            // new name is never replaced, and a source written meanwhile
            // is kept instead of deleted.
            let source = try await s3Browser.head(account: account, bucket: bucket, key: key)
            let removed = try await ObjectMove.move(key, etag: source.etag, to: newKey,
                                                    browser: s3Browser, account: account, bucket: bucket)
            actionError = removed ? nil : .unknown(message: String(localized: "sync.error.sourceChangedDuringMove"))
            await record(
                .copy,
                status: removed ? .success : .failure,
                account: account,
                bucket: bucket,
                key: newKey,
                message: "Renamed from \(key)"
            )
            await refreshIfStillShowing(account: account, bucket: bucket) {
                selection.remove(key)
            }
        } catch BucketeerError.preconditionFailed {
            // Either the name is taken or the source changed while it was read.
            let nameIsTaken = (try? await objectExists(account: account, bucket: bucket, key: newKey)) ?? true
            actionError = .unknown(message: nameIsTaken
                ? String(localized: "browser.action.rename.exists",
                         defaultValue: "An object with that name already exists in this folder.")
                : String(localized: "sync.error.sourceChangedDuringMove"))
        } catch let error as BucketeerError {
            actionError = error
            await record(.copy, status: .failure, account: account, bucket: bucket, key: key,
                         errorMessage: error.errorDescription)
        } catch {
            actionError = .unknown(message: error.localizedDescription)
            await record(.copy, status: .failure, account: account, bucket: bucket, key: key,
                         errorMessage: error.localizedDescription)
        }
    }

    /// Moves every object below `prefix` to `newPrefix`. Refuses an
    /// existing destination; a file changed meanwhile keeps its old key
    /// and is reported.
    private func renameFolder(_ prefix: String, to newPrefix: String, account: S3Account, bucket: String) async {
        do {
            let contents = try await FolderOperations.contents(
                of: prefix, browser: s3Browser, account: account, bucket: bucket
            )
            let kept = try await FolderOperations.move(
                contents, to: newPrefix, browser: s3Browser, account: account, bucket: bucket
            )
            actionError = kept.isEmpty ? nil : .unknown(message: String(localized: "sync.error.sourceChangedDuringMove"))
            await record(.copy, status: kept.isEmpty ? .success : .failure, account: account, bucket: bucket,
                         key: newPrefix, message: "Renamed from \(prefix)")
            await refreshIfStillShowing(account: account, bucket: bucket) {
                selection.remove(prefix)
            }
        } catch BucketeerError.preconditionFailed {
            actionError = .unknown(message: String(
                localized: "browser.action.rename.exists",
                defaultValue: "An object with that name already exists in this folder."
            ))
        } catch let error as BucketeerError {
            actionError = error
            await record(.copy, status: .failure, account: account, bucket: bucket, key: prefix,
                         errorMessage: error.errorDescription)
        } catch {
            actionError = .unknown(message: error.localizedDescription)
            await record(.copy, status: .failure, account: account, bucket: bucket, key: prefix,
                         errorMessage: error.localizedDescription)
        }
    }

    private func objectExists(account: S3Account, bucket: String, key: String) async throws -> Bool {
        do {
            _ = try await s3Browser.head(account: account, bucket: bucket, key: key)
            return true
        } catch BucketeerError.objectNotFound {
            return false
        }
    }

    /// Creates a zero-byte folder marker at `prefix`, the location
    /// captured when the New Folder sheet opened.
    func createFolder(named name: String, account: S3Account, bucket: String, prefix: String) async {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.contains("/") else {
            actionError = .unknown(
                message: String(
                    localized: "browser.action.newFolder.invalidName",
                    defaultValue: "Folder names cannot be empty or contain slashes."
                )
            )
            return
        }
        let folderPrefix = prefix + trimmed + "/"
        isPerformingAction = true
        defer { isPerformingAction = false }
        do {
            try await s3Browser.createFolder(
                account: account,
                bucket: bucket,
                prefix: folderPrefix
            )
            actionError = nil
            await record(.createFolder, status: .success, account: account, bucket: bucket, key: folderPrefix)
            await refreshIfStillShowing(account: account, bucket: bucket)
        } catch let error as BucketeerError {
            actionError = error
            await record(.createFolder, status: .failure, account: account, bucket: bucket, key: folderPrefix,
                         errorMessage: error.errorDescription)
        } catch {
            actionError = .unknown(message: error.localizedDescription)
            await record(.createFolder, status: .failure, account: account, bucket: bucket, key: folderPrefix,
                         errorMessage: error.localizedDescription)
        }
    }

    /// Applies `updateSelection` and reloads the listing only while the
    /// browser still shows the action's bucket. After a deep link moved
    /// elsewhere, the current selection and listing belong to another
    /// bucket and must stay untouched.
    private func refreshIfStillShowing(
        account: S3Account,
        bucket: String,
        updateSelection: () -> Void = {}
    ) async {
        guard self.account?.id == account.id, self.bucket == bucket else {
            return
        }
        updateSelection()
        await loadObjectsResetting()
    }

    // MARK: - Audit log

    private func record(
        _ kind: ActivityKind,
        status: ActivityStatus,
        account: S3Account,
        bucket: String,
        key: String? = nil,
        message: String? = nil,
        errorMessage: String? = nil
    ) async {
        guard let activityLog else { return }
        let entry = ActivityEntry(
            kind: kind,
            status: status,
            accountID: account.id,
            accountName: account.name,
            bucket: bucket,
            key: key,
            message: message,
            errorMessage: errorMessage
        )
        await activityLog.record(entry)
    }

    func loadBuckets() async {
        let token = bumpGeneration()
        await loadBuckets(token: token)
    }

    func loadMore() async {
        guard hasMore, !isLoading else { return }
        // Pagination keeps the current generation — appending into the
        // same navigation context, not creating a new one.
        await loadObjects(reset: false, token: requestGeneration)
    }

    func loadObjectsResetting() async {
        let token = bumpGeneration()
        await loadObjects(reset: true, token: token)
    }

    // MARK: - Internals

    @discardableResult
    private func bumpGeneration() -> UInt64 {
        requestGeneration &+= 1
        return requestGeneration
    }

    private func isStale(_ token: UInt64) -> Bool {
        token != requestGeneration
    }

    private func loadBuckets(token: UInt64) async {
        guard let account else { return }
        isLoading = true
        // Clear isLoading on every exit path,
        // including the stale-token short-circuits. Without this the
        // spinner stuck in the UI after rapid account switches.
        defer { if !isStale(token) { isLoading = false } }
        do {
            let result = try await s3Browser.listBuckets(account: account)
            guard !isStale(token), self.account?.id == account.id else { return }
            buckets = result
            error = nil
        } catch let error as BucketeerError {
            guard !isStale(token), self.account?.id == account.id else { return }
            self.error = error
            buckets = []
        } catch {
            guard !isStale(token), self.account?.id == account.id else { return }
            self.error = .unknown(message: error.localizedDescription)
            buckets = []
        }
    }

    private func loadObjects(reset: Bool, token: UInt64) async {
        guard let account, let bucket else { return }
        let prefixAtIssue = prefix
        if reset {
            objects = []
            continuationToken = nil
            hasMore = false
        }
        isLoading = true
        // Defer-based isLoading clearing so the
        // spinner stops on every exit path, including the stale-token
        // returns that previously short-circuited before the final
        // `isLoading = false`.
        defer { if !isStale(token) { isLoading = false } }
        do {
            let page = try await s3Browser.listObjects(
                account: account,
                bucket: bucket,
                prefix: prefixAtIssue,
                continuationToken: reset ? nil : continuationToken
            )
            guard !isStale(token),
                  self.account?.id == account.id,
                  self.bucket == bucket,
                  self.prefix == prefixAtIssue
            else { return }
            if reset {
                objects = page.objects
            } else {
                objects.append(contentsOf: page.objects)
            }
            continuationToken = page.continuationToken
            hasMore = page.hasMore
            error = nil
            // Phase 13.13 — opt-in Spotlight indexing. The indexer
            // is a no-op when the user hasn't enabled the toggle.
            if let spotlightIndexer {
                await spotlightIndexer.indexPage(
                    account: account,
                    bucket: bucket,
                    objects: page.objects
                )
            }
        } catch let error as BucketeerError {
            guard !isStale(token),
                  self.account?.id == account.id,
                  self.bucket == bucket,
                  self.prefix == prefixAtIssue
            else { return }
            self.error = error
            if reset { objects = [] }
        } catch {
            guard !isStale(token),
                  self.account?.id == account.id,
                  self.bucket == bucket,
                  self.prefix == prefixAtIssue
            else { return }
            self.error = .unknown(message: error.localizedDescription)
            if reset { objects = [] }
        }
    }
}
