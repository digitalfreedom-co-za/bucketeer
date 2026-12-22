//
//  ObjectListView.swift
//  Bucketeer
//
//  Created by Marcel R. G. Berger on 22.05.26.
//

import SwiftUI
import BucketeerCore

struct ObjectListView: View {
    @Bindable var viewModel: BrowserViewModel
    @Environment(AppContainer.self) private var container

    /// Pending delete, rename and new-folder payloads carry the account,
    /// bucket and prefix shown when the dialog opened. A deep link that
    /// switches location meanwhile must not redirect the action.
    private struct PendingAction<Payload>: Identifiable {
        let id = UUID()
        let account: S3Account
        let bucket: String
        let prefix: String
        let payload: Payload
    }

    @State private var pendingNewFolder: PendingAction<Void>?
    @State private var pendingRename: PendingAction<S3Object>?
    @State private var pendingDeletion: PendingAction<[S3Object]>?
    /// Sheet payloads capture account + bucket AT PRESENTATION TIME —
    /// reading `viewModel.account` live inside the sheet closure
    /// renders a blank, undismissable sheet when a deep link or
    /// account deletion clears the browser mid-presentation.
    struct ShareTarget: Identifiable {
        let id = UUID()
        let account: S3Account
        let bucket: String
        let object: S3Object
    }

    struct CrossCopyTarget: Identifiable {
        let id = UUID()
        let account: S3Account
        let bucket: String
        let keys: [String]
    }

    @State private var shareTarget: ShareTarget?
    @State private var dashboardViewModel: BucketDashboardViewModel?
    @State private var versionsViewModel: ObjectVersionsViewModel?
    @State private var metadataViewModel: ObjectMetadataViewModel?
    @State private var crossCopyTarget: CrossCopyTarget?

    var body: some View {
        Group {
            if let error = viewModel.error, viewModel.objects.isEmpty {
                errorPlaceholder(error)
            } else if viewModel.isLoading && viewModel.objects.isEmpty {
                ProgressView()
                    .controlSize(.large)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.filteredObjects.isEmpty, !viewModel.searchText.isEmpty {
                ContentUnavailableView.search
            } else if viewModel.objects.isEmpty {
                ContentUnavailableView(
                    "browser.empty.objects.title",
                    systemImage: "tray",
                    description: Text("browser.empty.objects.message")
                )
            } else {
                table
            }
        }
        // On the container, not the table: an empty folder shows no
        // table and must still accept drops.
        .dropDestination(for: URL.self) { urls, _ in
            handleURLDrop(urls)
        }
        .dropDestination(for: S3ObjectRef.self) { refs, _ in
            handleObjectRefDrop(refs)
        }
        .navigationTitle(viewModel.bucket ?? "")
        .navigationSubtitle(viewModel.prefix.isEmpty ? "" : viewModel.prefix)
        .searchable(text: $viewModel.searchText, prompt: Text("browser.search.placeholder"))
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button {
                    Task { await viewModel.goUp() }
                } label: {
                    Label("action.up", systemImage: "arrow.up")
                }
                .disabled(!viewModel.canGoUp)
            }
            if isBucketEncrypted {
                ToolbarItem(placement: .navigation) {
                    EncryptedBadge(help: "encryption.badge.bucket.help")
                }
            }
            ToolbarItem(placement: .principal) {
                BreadcrumbBar(viewModel: viewModel)
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    pendingNewFolder = pendingAction(())
                } label: {
                    Label("browser.action.newFolder", systemImage: "folder.badge.plus")
                }
                .keyboardShortcut("n", modifiers: [.command, .shift])
                .disabled(viewModel.account == nil || viewModel.bucket == nil)
            }
            // Phase 13.5 — Bucket dashboard.
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showDashboard()
                } label: {
                    Label("browser.action.dashboard", systemImage: "chart.bar.doc.horizontal")
                }
                .disabled(viewModel.account == nil || viewModel.bucket == nil)
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    Task { await uploadFiles() }
                } label: {
                    Label("action.upload", systemImage: "arrow.up.circle")
                }
                .keyboardShortcut("u", modifiers: .command)
                .disabled(viewModel.account == nil || viewModel.bucket == nil)
            }
            ToolbarItem(placement: .primaryAction) {
                Button(role: .destructive) {
                    let keys = viewModel.selection
                    requestDeletion(viewModel.objects.filter { keys.contains($0.key) })
                } label: {
                    Label("action.delete", systemImage: "trash")
                }
                .disabled(viewModel.selection.isEmpty)
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    Task { await viewModel.refresh() }
                } label: {
                    Label("action.refresh", systemImage: "arrow.clockwise")
                }
                .disabled(viewModel.isLoading)
            }
        }
        .contextMenu(forSelectionType: String.self) { selection in
            objectContextMenu(for: selection)
        }
        .sheet(item: $pendingNewFolder) { target in
            NewFolderSheet { name in
                await viewModel.createFolder(
                    named: name, account: target.account, bucket: target.bucket, prefix: target.prefix
                )
            }
        }
        .sheet(item: $pendingRename) { target in
            RenameSheet(original: target.payload.displayName) { newName in
                await viewModel.rename(
                    key: target.payload.key, to: newName, account: target.account, bucket: target.bucket
                )
            }
        }
        .sheet(item: $shareTarget) { target in
            PresignedURLSheet(
                account: target.account,
                bucket: target.bucket,
                object: target.object,
                generator: container.s3Browser,
                activityLog: container.activityLog
            )
        }
        .sheet(
            isPresented: Binding(
                get: { dashboardViewModel != nil },
                set: { if !$0 { dashboardViewModel = nil } }
            )
        ) {
            if let dashboardViewModel {
                BucketDashboardSheet(viewModel: dashboardViewModel)
            }
        }
        .sheet(
            isPresented: Binding(
                get: { versionsViewModel != nil },
                set: { if !$0 { versionsViewModel = nil } }
            )
        ) {
            if let versionsViewModel {
                ObjectVersionsSheet(viewModel: versionsViewModel)
            }
        }
        .sheet(
            isPresented: Binding(
                get: { metadataViewModel != nil },
                set: { if !$0 { metadataViewModel = nil } }
            )
        ) {
            if let metadataViewModel {
                ObjectMetadataSheet(viewModel: metadataViewModel)
            }
        }
        .sheet(item: $crossCopyTarget) { target in
            CrossAccountCopySheet(
                sourceAccount: target.account,
                sourceBucket: target.bucket,
                keys: target.keys,
                accounts: container.accountListViewModel.accounts,
                isEncryptedToPlain: { destAcc, destBucket in
                    await container.crossAccountCopyCoordinator.isEncryptedToPlain(
                        sourceAccount: target.account,
                        sourceBucket: target.bucket,
                        destinationAccount: destAcc,
                        destinationBucket: destBucket
                    )
                },
                onSubmit: { destAcc, destBucket, destPrefix, keepSource, allowsDecryptedCopies in
                    await container.crossAccountCopyCoordinator.copy(
                        sourceAccount: target.account,
                        sourceBucket: target.bucket,
                        keys: target.keys,
                        destinationAccount: destAcc,
                        destinationBucket: destBucket,
                        destinationPrefix: destPrefix,
                        keepSource: keepSource,
                        allowsDecryptedCopies: allowsDecryptedCopies
                    )
                }
            )
        }
        .confirmationDialog(
            confirmationTitle(),
            isPresented: Binding(
                get: { pendingDeletion != nil },
                set: { if !$0 { pendingDeletion = nil } }
            ),
            titleVisibility: .visible,
            presenting: pendingDeletion
        ) { target in
            Button("action.delete", role: .destructive) {
                let keys = target.payload.map(\.key)
                pendingDeletion = nil
                Task { await viewModel.delete(keys: keys, account: target.account, bucket: target.bucket) }
            }
            Button("action.cancel", role: .cancel) {
                pendingDeletion = nil
            }
        } message: { target in
            let items = target.payload
            if items.count == 1, items[0].isFolder {
                Text("browser.action.delete.confirm.folder \(items[0].displayName)")
            } else if items.count == 1 {
                Text("browser.action.delete.confirm.single \(items[0].displayName)")
            } else {
                Text("browser.action.delete.confirm.multi \(items.count)")
            }
        }
        .alert(
            "browser.action.errorTitle",
            isPresented: Binding(
                get: { viewModel.actionError != nil },
                set: { if !$0 { viewModel.actionError = nil } }
            ),
            presenting: viewModel.actionError
        ) { _ in
            Button("action.ok", role: .cancel) { viewModel.actionError = nil }
        } message: { error in
            Text(error.errorDescription ?? "")
        }
        #if DEBUG
        .task(id: container.screenshotDemo?.stage?.objectSheet) {
            showScreenshotDemoSheet(container.screenshotDemo?.stage?.objectSheet)
        }
        #endif
        .focusable()
        .onKeyPress(.space) {
            guard let object = resolvedSingleSelection(), !object.isFolder else {
                return .ignored
            }
            Task { await openQuickLook(for: object) }
            return .handled
        }
    }

    /// Resolve the table selection (Set<String>) into a single S3Object,
    /// or nil if zero or many are selected.
    private func resolvedSingleSelection() -> S3Object? {
        guard viewModel.selection.count == 1,
              let key = viewModel.selection.first
        else { return nil }
        return viewModel.objects.first(where: { $0.key == key })
    }

    /// Spacebar handler — surface the system Quick Look panel for the
    /// currently selected file. Triggers a cache fetch if needed; in the
    /// "requires explicit click" size band, the cache will still
    /// materialise on direct request.
    private func openQuickLook(for object: S3Object) async {
        guard let account = viewModel.account,
              let bucket = viewModel.bucket
        else { return }
        do {
            let url = try await container.previewCache.materialise(
                account: account,
                bucket: bucket,
                object: object
            )
            QuickLookPanelController.shared.show(url: url)
        } catch let error as BucketeerError {
            viewModel.actionError = error
        } catch {
            viewModel.actionError = .unknown(message: error.localizedDescription)
        }
    }

    // MARK: - Subviews

    private var table: some View {
        Table(viewModel.filteredObjects, selection: $viewModel.selection) {
            TableColumn("table.column.name") { object in
                HStack(spacing: 8) {
                    Image(systemName: object.isFolder ? "folder.fill" : iconName(for: object))
                        .foregroundStyle(object.isFolder ? Color.accentInk : .secondary)
                    Text(object.displayName)
                }
                .onTapGesture(count: 2) { handleOpen(object) }
                .draggable(objectRef(for: object))
            }
            TableColumn("table.column.size") { object in
                if !object.isFolder {
                    Text(ByteCountFormatter.string(fromByteCount: object.size, countStyle: .file))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
            }
            .width(min: 80, ideal: 100)
            TableColumn("table.column.modified") { object in
                if !object.isFolder, let modified = object.knownLastModified {
                    Text(modified, style: .date)
                        .foregroundStyle(.secondary)
                }
            }
            .width(min: 120, ideal: 150)
            TableColumn("table.column.storage") { object in
                Text(object.storageClass ?? "")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .width(min: 80, ideal: 100)
        }
        .onAppear {
            if viewModel.objects.isEmpty {
                Task { await viewModel.loadObjectsResetting() }
            }
        }
        .overlay(alignment: .bottom) {
            if viewModel.hasMore {
                Button("action.loadMore") {
                    Task { await viewModel.loadMore() }
                }
                .buttonStyle(.honeyProminent)
                .padding(.bottom, 8)
            }
        }
    }

    /// Build the drag payload for a row. Folders carry their key as well
    /// so the destination can build a folder-marker rename if needed.
    private func objectRef(for object: S3Object) -> S3ObjectRef {
        S3ObjectRef(
            accountID: viewModel.account?.id ?? UUID(),
            bucket: viewModel.bucket ?? "",
            key: object.key,
            displayName: object.displayName,
            size: object.size,
            etag: object.etag,
            isFolder: object.isFolder
        )
    }

    /// File-URL drop handler — uploads every dropped URL into the
    /// current prefix. Returns true so the system shows the drop
    /// accepted animation; the actual upload runs async.
    private func handleURLDrop(_ urls: [URL]) -> Bool {
        guard let account = viewModel.account,
              let bucket = viewModel.bucket
        else { return false }
        let prefix = viewModel.prefix
        Task {
            await container.dragDropCoordinator.uploadDroppedURLs(
                urls,
                account: account,
                bucket: bucket,
                prefix: prefix
            )
        }
        return true
    }

    /// Intra-app object drop — server-side copy (same account) or
    /// cross-account round-trip via the coordinator. Self-drops (drag a
    /// row back onto its own list) are filtered out in the coordinator.
    private func handleObjectRefDrop(_ refs: [S3ObjectRef]) -> Bool {
        guard let account = viewModel.account,
              let bucket = viewModel.bucket
        else { return false }
        let prefix = viewModel.prefix
        Task {
            await container.dragDropCoordinator.dropObjectRefs(
                refs,
                destinationAccount: account,
                destinationBucket: bucket,
                destinationPrefix: prefix
            )
        }
        return true
    }

    @ViewBuilder
    private func objectContextMenu(for selection: Set<String>) -> some View {
        let resolved = viewModel.objects.filter { selection.contains($0.key) }
        if resolved.count == 1, let object = resolved.first {
            if !object.isFolder {
                Button("browser.action.open", systemImage: "arrow.up.forward.app") {
                    openObject(object)
                }
                openWithMenu(for: object)
                Divider()
                Button("action.download", systemImage: "arrow.down.circle") {
                    Task { await downloadObject(object) }
                }
                Button("share.menu.getLink", systemImage: "link") {
                    if let account = viewModel.account, let bucket = viewModel.bucket {
                        shareTarget = ShareTarget(
                            account: account,
                            bucket: bucket,
                            object: object
                        )
                    }
                }
                // Phase 13.6 — version browser. Only meaningful on the
                // S3 family; Azure surfaces a clear "not supported"
                // banner inside the sheet if the user lands there.
                Button("versions.menu.show", systemImage: "clock.arrow.circlepath") {
                    showVersions(of: object.key)
                }
                // Phase 13.11 — copy a `bucketeer://object/…` deep
                // link to the clipboard so it can be shared in
                // Slack / Mail / Notes etc.
                Button("deeplink.menu.copy", systemImage: "link.circle") {
                    if let account = viewModel.account, let bucket = viewModel.bucket {
                        let link = BucketeerDeepLink.object(
                            accountID: account.id,
                            bucket: bucket,
                            key: object.key
                        )
                        if let url = link.url {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(url.absoluteString, forType: .string)
                        }
                    }
                }
                // Phase 13.7 — metadata + tags editor.
                Button("metadata.menu.edit", systemImage: "tag") {
                    showMetadata(of: object.key)
                }
            }
            Button("action.rename", systemImage: "pencil") {
                pendingRename = pendingAction(object)
            }
            Divider()
            Button("action.delete", systemImage: "trash", role: .destructive) {
                requestDeletion([object])
            }
            // Phase 13.14 — cross-account copy / move.
            Button("crossCopy.menu.start", systemImage: "arrow.right.arrow.left.square") {
                startCrossCopy(keys: [object.key])
            }
            .disabled(!hasMultipleAccounts)
        } else if !resolved.isEmpty {
            Button("action.delete.multi \(resolved.count)", systemImage: "trash", role: .destructive) {
                requestDeletion(resolved)
            }
            Button("crossCopy.menu.start.multi \(resolved.count)", systemImage: "arrow.right.arrow.left.square") {
                startCrossCopy(keys: resolved.map(\.key))
            }
            .disabled(!hasMultipleAccounts)
        }
    }

    private func openWithMenu(for object: S3Object) -> some View {
        Menu("browser.action.openWith") {
            ForEach(OpenWithController.applications(forFileNamed: object.displayName), id: \.self) { appURL in
                Button {
                    openObject(object, with: appURL)
                } label: {
                    Text(FileManager.default.displayName(atPath: appURL.path))
                }
            }
            Divider()
            Button("browser.action.openWith.other") {
                guard let account = viewModel.account, let bucket = viewModel.bucket else { return }
                Task {
                    await container.openWithController.openWithChosenApplication(
                        object,
                        account: account,
                        bucket: bucket
                    )
                }
            }
        }
    }

    /// True only when at least two accounts are configured — the
    /// cross-account copy entry has no meaning with just one.
    private var hasMultipleAccounts: Bool {
        container.accountListViewModel.accounts.count >= 2
    }

    /// Cross-account copy is a Pro pillar. Free users get the paywall
    /// instead of the target sheet — same gate the mount and sync
    /// entries already apply.
    private func startCrossCopy(keys: [String]) {
        guard container.entitlementManager.isUnlocked(.s3ToS3Copy) else {
            NotificationCenter.default.post(
                name: .showBucketeerPaywall,
                object: EntitlementManager.ProFeature.s3ToS3Copy
            )
            return
        }
        guard let account = viewModel.account, let bucket = viewModel.bucket else { return }
        crossCopyTarget = CrossCopyTarget(
            account: account,
            bucket: bucket,
            keys: keys
        )
    }

    // MARK: - Actions

    private func showDashboard() {
        guard let account = viewModel.account, let bucket = viewModel.bucket else { return }
        dashboardViewModel = BucketDashboardViewModel(account: account, bucket: bucket, browser: container.s3Browser)
    }

    private func showVersions(of key: String) {
        guard let account = viewModel.account, let bucket = viewModel.bucket else { return }
        versionsViewModel = ObjectVersionsViewModel(account: account, bucket: bucket, key: key, browser: container.s3Browser)
    }

    private func showMetadata(of key: String) {
        guard let account = viewModel.account, let bucket = viewModel.bucket else { return }
        metadataViewModel = ObjectMetadataViewModel(account: account, bucket: bucket, key: key, browser: container.s3Browser)
    }

    #if DEBUG
    private func showScreenshotDemoSheet(_ sheet: ScreenshotDemoStage.ObjectSheet?) {
        switch sheet {
        case .dashboard: showDashboard()
        case .versions(let key): showVersions(of: key)
        case .metadata(let key): showMetadata(of: key)
        case nil: break
        }
    }
    #endif

    private func uploadFiles() async {
        guard let account = viewModel.account, let bucket = viewModel.bucket else { return }
        let prefix = viewModel.prefix
        let urls = await FilePickers.pickFiles(
            title: String(localized: "upload.picker.title",
                          defaultValue: "Choose files to upload"),
            allowsMultipleSelection: true
        )
        guard !urls.isEmpty else { return }
        await container.transferQueueViewModel.enqueueUploads(
            account: account,
            bucket: bucket,
            prefix: prefix,
            fileURLs: urls
        )
    }

    private var isBucketEncrypted: Bool {
        guard let account = viewModel.account, let bucket = viewModel.bucket else { return false }
        return container.encryptionKeysViewModel.isEncrypted(accountID: account.id, bucket: bucket)
    }

    private func downloadObject(_ object: S3Object) async {
        guard let account = viewModel.account, let bucket = viewModel.bucket else { return }
        guard let target = await FilePickers.pickSaveLocation(
            suggestedName: object.displayName
        ) else { return }
        await container.transferQueueViewModel.enqueueDownload(
            account: account,
            bucket: bucket,
            key: object.key,
            to: target
        )
    }

    private func handleOpen(_ object: S3Object) {
        if object.isFolder {
            Task { await viewModel.openFolder(object) }
        } else {
            openObject(object)
        }
    }

    /// `application == nil` opens with the default app.
    private func openObject(_ object: S3Object, with application: URL? = nil) {
        guard let account = viewModel.account, let bucket = viewModel.bucket else { return }
        Task {
            await container.openWithController.open(
                object,
                account: account,
                bucket: bucket,
                application: application
            )
        }
    }

    /// Captures the location shown right now; nil when no bucket is open.
    private func pendingAction<Payload>(_ payload: Payload) -> PendingAction<Payload>? {
        guard let account = viewModel.account, let bucket = viewModel.bucket else { return nil }
        return PendingAction(account: account, bucket: bucket, prefix: viewModel.prefix, payload: payload)
    }

    private func requestDeletion(_ objects: [S3Object]) {
        guard !objects.isEmpty else { return }
        pendingDeletion = pendingAction(objects)
    }

    private func confirmationTitle() -> LocalizedStringKey {
        pendingDeletion?.payload.count == 1
            ? "browser.action.delete.title.single"
            : "browser.action.delete.title.multi"
    }

    // MARK: - Helpers

    private func iconName(for object: S3Object) -> String {
        let lower = object.displayName.lowercased()
        if lower.hasSuffix(".pdf") { return "doc.richtext" }
        if lower.hasSuffix(".jpg") || lower.hasSuffix(".jpeg") || lower.hasSuffix(".png")
            || lower.hasSuffix(".gif") || lower.hasSuffix(".heic") {
            return "photo"
        }
        if lower.hasSuffix(".mp4") || lower.hasSuffix(".mov") { return "film" }
        if lower.hasSuffix(".mp3") || lower.hasSuffix(".wav") || lower.hasSuffix(".m4a") {
            return "music.note"
        }
        if lower.hasSuffix(".zip") || lower.hasSuffix(".tar") || lower.hasSuffix(".gz") {
            return "archivebox"
        }
        if lower.hasSuffix(".txt") || lower.hasSuffix(".md") || lower.hasSuffix(".log") {
            return "doc.text"
        }
        if lower.hasSuffix(".json") || lower.hasSuffix(".yaml") || lower.hasSuffix(".yml")
            || lower.hasSuffix(".xml") || lower.hasSuffix(".html") {
            return "curlybraces"
        }
        return "doc"
    }

    private func errorPlaceholder(_ error: BucketeerError) -> some View {
        ContentUnavailableView {
            Label("browser.error.title", systemImage: "exclamationmark.triangle")
        } description: {
            Text(error.errorDescription ?? "")
        } actions: {
            Button("action.retry") {
                Task { await viewModel.refresh() }
            }
        }
    }
}
