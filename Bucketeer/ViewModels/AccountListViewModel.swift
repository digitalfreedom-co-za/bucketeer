//
//  AccountListViewModel.swift
//  Bucketeer
//
//  Created by Marcel R. G. Berger on 22.05.26.
//

import Foundation
import os
import BucketeerCore

@MainActor
@Observable
final class AccountListViewModel {
    var accounts: [S3Account] = []
    var error: BucketeerError?

    private let accountStore: any AccountStoring
    private let keychainStore: any KeychainStoring
    private let clientFactory: S3ClientFactory
    private let azureCredentialsCache: AzureCredentialsCache
    private let transferManager: TransferManager
    private let activityLog: (any ActivityLogging)?
    /// Tells the File Provider extension's own caches that an account
    /// changed. `nil` in tests.
    private let credentialsRevision: CredentialsRevision?
    /// Hand the indexer to the
    /// view model so account-delete purges the right sub-domain
    /// instead of nuking the whole Bucketeer Spotlight index.
    var spotlightIndexer: SpotlightIndexer?

    init(
        accountStore: any AccountStoring,
        keychainStore: any KeychainStoring,
        clientFactory: S3ClientFactory,
        azureCredentialsCache: AzureCredentialsCache,
        transferManager: TransferManager,
        activityLog: (any ActivityLogging)? = nil,
        credentialsRevision: CredentialsRevision? = nil
    ) {
        self.accountStore = accountStore
        self.keychainStore = keychainStore
        self.clientFactory = clientFactory
        self.azureCredentialsCache = azureCredentialsCache
        self.transferManager = transferManager
        self.activityLog = activityLog
        self.credentialsRevision = credentialsRevision
    }

    /// Flush both credential caches so a deleted or edited account does
    /// not leak signing material into subsequent requests. The Azure cache
    /// is per-process-only — no AWSClient shutdown is required, but the
    /// signer must be re-derived from the (possibly rotated) Keychain
    /// value on the next request. The revision bump reaches the caches
    /// of the File Provider extension.
    private func invalidateAllCaches(for accountID: UUID) async {
        credentialsRevision?.bump(for: accountID)
        await clientFactory.invalidate(accountID: accountID)
        await azureCredentialsCache.invalidate(accountID: accountID)
    }

    func refresh() async {
        do {
            accounts = try await accountStore.all()
        } catch let error as BucketeerError {
            self.error = error
        } catch {
            self.error = .unknown(message: error.localizedDescription)
        }
    }

    /// Loads the stored credentials for an account from the Keychain.
    /// Throws `credentialsMissing` only when no item is stored, so the
    /// edit sheet can tell a missing entry from a Keychain failure.
    func loadCredentials(for accountID: UUID) async throws -> AccountCredentials {
        try await keychainStore.load(for: accountID)
    }

    /// Saves the account in Keychain first, then in the SwiftData store.
    /// If the SwiftData write fails the rollback strategy depends on
    /// whether this is an edit or a create — on edit
    /// we used to delete the original credentials too, which destroyed
    /// the user's existing access when only the metadata write failed.
    ///
    /// When the supplied `credentials` has an empty `secretKey`, the
    /// existing Keychain entry is left untouched and any non-empty
    /// fields from `credentials` are merged on top. This is the edit
    /// path where the user changes only metadata without re-entering
    /// the secret. If the merged result still lacks the secret (or the
    /// access key, outside Azure), nothing is written and
    /// `credentialsMissing` is returned.
    @discardableResult
    func save(account: S3Account, credentials: AccountCredentials) async -> BucketeerError? {
        // Snapshot any existing credentials *before* the new save so
        // we can restore them if the SwiftData write fails on an edit.
        // "No item stored" (credentialsMissing from errSecItemNotFound)
        // legitimately means create; any OTHER Keychain failure must
        // abort — treating a transient error as "create" would make a
        // later rollback DELETE the user's real credentials, and the
        // merge below would overwrite them with an empty secret.
        let previousCredentials: AccountCredentials?
        do {
            previousCredentials = try await keychainStore.load(for: account.id)
        } catch BucketeerError.credentialsMissing {
            previousCredentials = nil
        } catch let error as BucketeerError {
            self.error = error
            return error
        } catch {
            let wrapped = BucketeerError.unknown(message: error.localizedDescription)
            self.error = wrapped
            return wrapped
        }
        let isEdit = previousCredentials != nil
        let effective = Self.mergeCredentials(
            existing: previousCredentials,
            form: credentials
        )
        // Nothing (or only blank keys) stored and the form left blank:
        // storing that would report success and then fail every request
        // as an authentication error. Write nothing instead.
        guard Self.isComplete(effective, provider: account.provider) else {
            self.error = .credentialsMissing
            return .credentialsMissing
        }

        do {
            try await keychainStore.save(effective, for: account.id)
        } catch let error as BucketeerError {
            self.error = error
            return error
        } catch {
            let wrapped = BucketeerError.unknown(message: error.localizedDescription)
            self.error = wrapped
            return wrapped
        }

        do {
            try await accountStore.upsert(account)
        } catch let error as BucketeerError {
            await rollbackCredentials(
                for: account.id,
                previous: previousCredentials,
                isEdit: isEdit
            )
            self.error = error
            return error
        } catch {
            await rollbackCredentials(
                for: account.id,
                previous: previousCredentials,
                isEdit: isEdit
            )
            let wrapped = BucketeerError.unknown(message: error.localizedDescription)
            self.error = wrapped
            return wrapped
        }

        // Credentials may have changed — drop any cached AWSClient that
        // still holds the old signing material.
        await invalidateAllCaches(for: account.id)
        await refresh()
        await record(
            isEdit ? .accountUpdated : .accountAdded,
            status: .info,
            account: account
        )
        return nil
    }

    /// Restore the pre-save credentials on a partial-failure rollback.
    /// - For an **edit**: rewrite the previous credentials so the
    ///   account stays usable.
    /// - For a **create**: delete the orphaned entry so we don't leave
    ///   junk in the Keychain for an account that never made it into
    ///   the SwiftData store.
    ///
    /// The caches are flushed whether or not the restore succeeds: the
    /// app or the extension may already have read the new credentials.
    private func rollbackCredentials(
        for accountID: UUID,
        previous: AccountCredentials?,
        isEdit: Bool
    ) async {
        let id = accountID.uuidString
        do {
            if isEdit, let previous {
                CredentialLog.logger.info("credential.restore reason=accountSaveFailed account=\(id, privacy: .public)")
                try await keychainStore.save(previous, for: accountID)
            } else {
                CredentialLog.logger.info("credential.delete reason=accountCreateFailed account=\(id, privacy: .public)")
                try await keychainStore.delete(for: accountID)
            }
        } catch {
            CredentialLog.logger.error("credential.rollback failed account=\(id, privacy: .public)")
        }
        await invalidateAllCaches(for: accountID)
    }

    /// Removes the account record first so the UI never shows an entry
    /// that has no working credentials; then removes the credential.
    /// A Keychain failure is logged via `error` but does not undo the
    /// account delete — orphan credentials are harmless without an
    /// account record referencing them and are cleaned up on next save.
    @discardableResult
    func delete(account: S3Account, mounts: MountController) async -> BucketeerError? {
        let failure = await mounts.whileAccountUnmounted(account.id) {
            await removeAccount(account)
        }
        if let failure { error = failure }
        return failure
    }

    private func removeAccount(_ account: S3Account) async -> BucketeerError? {
        // Cancel any in-flight transfers for this account so workers
        // don't try to use the AWSClient we're about to shut down.
        await transferManager.cancelAll(for: account.id)

        do {
            try await accountStore.delete(id: account.id)
        } catch let error as BucketeerError {
            self.error = error
            return error
        } catch {
            let wrapped = BucketeerError.unknown(message: error.localizedDescription)
            self.error = wrapped
            return wrapped
        }

        CredentialLog.logger.info(
            "credential.delete reason=accountDeleted account=\(account.id.uuidString, privacy: .public)"
        )
        do {
            try await keychainStore.delete(for: account.id)
        } catch let error as BucketeerError {
            self.error = error
        } catch {
            self.error = .unknown(message: error.localizedDescription)
        }

        await invalidateAllCaches(for: account.id)
        // Targeted Spotlight purge.
        // Other accounts' search results stay intact.
        if let spotlightIndexer {
            await spotlightIndexer.purgeAccount(account.id)
        }
        await refresh()
        await record(.accountDeleted, status: .info, account: account)
        return nil
    }

    // MARK: - Audit log

    private func record(
        _ kind: ActivityKind,
        status: ActivityStatus,
        account: S3Account
    ) async {
        guard let activityLog else { return }
        await activityLog.record(
            ActivityEntry(
                kind: kind,
                status: status,
                accountID: account.id,
                accountName: account.name
            )
        )
    }

    /// Validates the supplied account configuration and credentials by
    /// listing the buckets the account would show. The throwaway client
    /// is shut down before the call returns; nothing is persisted. Use
    /// this from the Add/Edit Account sheet to verify a connection
    /// before the user commits. Empty fields fall back to the stored
    /// credentials, so a Test from the edit sheet works without
    /// re-entering the secret.
    func testConnection(
        account: S3Account,
        credentials: AccountCredentials
    ) async -> BucketeerError? {
        // Same not-found vs transient-error distinction as save():
        // a Keychain hiccup must surface, not silently degrade the
        // test into "use the blank form secret".
        let existing: AccountCredentials?
        do {
            existing = try await keychainStore.load(for: account.id)
        } catch BucketeerError.credentialsMissing {
            existing = nil
        } catch let error as BucketeerError {
            return error
        } catch {
            return .unknown(message: error.localizedDescription)
        }
        let effective = Self.mergeCredentials(existing: existing, form: credentials)
        guard Self.isComplete(effective, provider: account.provider) else {
            return .credentialsMissing
        }
        do {
            switch account.provider.family {
            case .s3:
                try await S3ClientFactory.testConnection(
                    for: account,
                    credentials: effective
                )
            case .azureBlob:
                try await AzureBlobObjectStore.testConnection(
                    account: account,
                    credentials: effective
                )
            }
            return nil
        } catch let error as BucketeerError {
            return error
        } catch {
            return .unknown(message: error.localizedDescription)
        }
    }

    /// Merge the form-supplied credentials over the stored copy. Any
    /// blank field falls back to the stored value, so users can edit
    /// metadata without re-typing the secret. With no stored entry
    /// (create mode), the form value is used verbatim.
    ///
    /// Pure function over the snapshot `save()` already loaded — the
    /// old version re-read the Keychain with `try?`, so a transient
    /// Keychain error silently degraded an edit into "use the blank
    /// form secret" and overwrote valid credentials.
    static func mergeCredentials(
        existing: AccountCredentials?,
        form: AccountCredentials
    ) -> AccountCredentials {
        guard let existing else { return form }
        return AccountCredentials(
            accessKey: isBlank(form.accessKey) ? existing.accessKey : form.accessKey,
            secretKey: isBlank(form.secretKey) ? existing.secretKey : form.secretKey,
            sessionToken: form.sessionToken ?? existing.sessionToken
        )
    }

    /// Whether the credentials can sign a request. Azure derives its
    /// access key from the storage-account name, so only the secret is
    /// required there; every other provider needs both keys.
    nonisolated static func isComplete(_ credentials: AccountCredentials, provider: S3Provider) -> Bool {
        if isBlank(credentials.secretKey) { return false }
        if provider.hidesAccessKeyField { return true }
        return !isBlank(credentials.accessKey)
    }

    /// Empty or whitespace-only — treated as "not entered".
    nonisolated static func isBlank(_ value: String) -> Bool {
        value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
