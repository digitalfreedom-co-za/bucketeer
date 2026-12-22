//
//  BucketListView.swift
//  Bucketeer
//
//  Created by Marcel R. G. Berger on 22.05.26.
//

import SwiftUI
import BucketeerCore

struct BucketListView: View {
    @Bindable var viewModel: BrowserViewModel
    @Environment(AppContainer.self) private var container
    @State private var bucketToUnmount: (account: S3Account, bucket: String)?

    var body: some View {
        content
            .alert("mount.action.unmount", isPresented: Binding(
                get: { bucketToUnmount != nil },
                set: { if !$0 { bucketToUnmount = nil } }
            ), presenting: bucketToUnmount) { target in
                Button("action.cancel", role: .cancel) {}
                Button("mount.action.unmount") {
                    Task { await container.mountController.unmount(account: target.account, bucket: target.bucket) }
                }
            } message: { target in
                Text(verbatim: "\(target.account.name) · \(target.bucket)\n\n") + Text("mount.unmount.warning")
            }
    }

    private var content: some View {
        Group {
            if viewModel.isLoading && viewModel.buckets.isEmpty {
                ProgressView()
                    .controlSize(.large)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = viewModel.error, viewModel.buckets.isEmpty {
                ContentUnavailableView {
                    Label("browser.error.title", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(error.errorDescription ?? "")
                } actions: {
                    Button("action.retry") {
                        Task { await viewModel.loadBuckets() }
                    }
                }
            } else if viewModel.buckets.isEmpty {
                ContentUnavailableView(
                    "browser.empty.buckets.title",
                    systemImage: "tray",
                    description: Text("browser.empty.buckets.message")
                )
            } else {
                bucketGrid
            }
        }
        .navigationTitle(viewModel.account?.name ?? "")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    Task { await viewModel.loadBuckets() }
                } label: {
                    Label("action.refresh", systemImage: "arrow.clockwise")
                }
                .disabled(viewModel.isLoading)
            }
        }
    }

    private var bucketGrid: some View {
        ScrollView {
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 180), spacing: 16)],
                spacing: 16
            ) {
                ForEach(viewModel.buckets) { bucket in
                    bucketCard(bucket)
                        .onTapGesture(count: 2) {
                            Task { await viewModel.openBucket(bucket.name) }
                        }
                        .dropDestination(for: URL.self) { urls, _ in
                            handleURLDrop(urls, into: bucket.name)
                        }
                        .dropDestination(for: S3ObjectRef.self) { refs, _ in
                            handleObjectRefDrop(refs, into: bucket.name)
                        }
                }
            }
            .padding()
        }
    }

    @ViewBuilder
    private func bucketCard(_ bucket: S3Bucket) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Image(systemName: "tray.full.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(.accentInk)
                    .accessibilityHidden(true)
                Spacer()
                if isEncrypted(bucket) {
                    EncryptedBadge(help: "encryption.badge.bucket.help")
                }
            }
            Text(bucket.name)
                .font(.headline)
                .lineLimit(2)
            if let created = bucket.createdAt {
                Text(created, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(.separator, lineWidth: 0.5)
        )
        .contextMenu {
            Button("action.open", systemImage: "arrow.up.right.square") {
                Task { await viewModel.openBucket(bucket.name) }
            }
            Divider()
            mountMenu(for: bucket)
        }
    }

    private func isEncrypted(_ bucket: S3Bucket) -> Bool {
        guard let account = viewModel.account else { return false }
        return container.encryptionKeysViewModel.isEncrypted(accountID: account.id, bucket: bucket.name)
    }

    @ViewBuilder
    private func mountMenu(for bucket: S3Bucket) -> some View {
        if let account = viewModel.account {
            if container.mountController.isMounted(account: account, bucket: bucket.name) {
                Button("mount.action.unmount", systemImage: "eject") {
                    bucketToUnmount = (account, bucket.name)
                }
            } else if isEncrypted(bucket) {
                Button("mount.action.mount.encrypted", systemImage: "lock.shield") {}
                    .disabled(true)
            } else if container.entitlementManager.isUnlocked(.mountDrive) {
                Button("mount.action.mount", systemImage: "externaldrive.badge.plus") {
                    Task { await container.mountController.mount(account: account, bucket: bucket.name) }
                }
            } else {
                Button("mount.action.mount.locked", systemImage: "lock.fill") {
                    NotificationCenter.default.post(name: .showBucketeerPaywall, object: EntitlementManager.ProFeature.mountDrive)
                }
            }
        }
    }
}

extension Notification.Name {
    /// Posted to surface the paywall sheet from anywhere in the view
    /// tree. Sent with an optional `EntitlementManager.ProFeature` in
    /// `object` so the sheet can lead with the feature the user was
    /// trying to use.
    static let showBucketeerPaywall = Notification.Name("bucketeer.showPaywall")
}

extension BucketListView {
    /// Finder → bucket card. Uploads dropped files to the bucket root.
    private func handleURLDrop(_ urls: [URL], into bucket: String) -> Bool {
        guard let account = viewModel.account else { return false }
        Task {
            await container.dragDropCoordinator.uploadDroppedURLs(
                urls,
                account: account,
                bucket: bucket,
                prefix: ""
            )
        }
        return true
    }

    /// Object-row → bucket card. Server-side copy when same account /
    /// same provider, cross-account round-trip otherwise. Source-account
    /// resolution lives inside the coordinator.
    private func handleObjectRefDrop(_ refs: [S3ObjectRef], into bucket: String) -> Bool {
        guard let destinationAccount = viewModel.account else { return false }
        Task {
            await container.dragDropCoordinator.dropObjectRefs(
                refs,
                destinationAccount: destinationAccount,
                destinationBucket: bucket,
                destinationPrefix: ""
            )
        }
        return true
    }
}
