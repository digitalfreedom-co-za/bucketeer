//
//  AppEnvironment.swift
//  Bucketeer
//
//  Created by Marcel R. G. Berger on 22.05.26.
//

import Foundation

/// Static configuration shared between host app, File Provider
/// extension, and any helper. Lives here as compile-time constants —
/// these values match what's encoded in `Info.plist` and `.entitlements`.
public enum AppEnvironment {
    public static let supportPortalURL = URL(string: "https://support.apps.digitalfreedom.co.za")!


    /// App Group container shared with the File Provider extension.
    /// Backs the SwiftData store so the extension can read account
    /// metadata.
    public static let appGroupIdentifier = "group.za.co.digitalfreedom.bucketeer"

    /// `kSecAttrService` used for every credential entry.
    public static let keychainService = "za.co.digitalfreedom.bucketeer"

    /// Apple Developer team identifier.
    public static let teamIdentifier = "7TSZJCJY88"

    /// `kSecAttrAccessGroup` value. The team prefix is required for
    /// Keychain to recognise the group at runtime.
    public static let keychainAccessGroup = "\(teamIdentifier).za.co.digitalfreedom.bucketeer.shared"

    /// Filename of the SwiftData store inside the App Group container.
    public static let swiftDataStoreFileName = "Bucketeer.store"

    /// Filename of the *host-only* activity log store. Kept out of the
    /// App Group container on purpose — the File Provider extension
    /// has no use for audit history and would needlessly load the
    /// schema otherwise. Lives in the sandbox Application Support
    /// directory.
    public static let activityStoreFileName = "BucketeerActivity.store"

    /// Filename of the *host-only* trash store. Phase 13.4. Separate
    /// container so soft-delete writes never touch the App Group or
    /// activity stores.
    public static let trashStoreFileName = "BucketeerTrash.store"

    /// Subdirectory under Application Support that holds cached
    /// payloads of trashed objects. The store owns this directory:
    /// adds files on `record(cachedAt:)`, removes them on `forget`
    /// and `purgeExpired`.
    public static let trashCacheDirectoryName = "Trash"

    /// Filename of the host-only auto-tagging rule store. Phase 13.8.
    public static let autoTagStoreFileName = "BucketeerAutoTags.store"

    /// Filename of the host-only resumable-upload checkpoint store.
    /// Phase 13.10.
    public static let checkpointStoreFileName = "BucketeerCheckpoints.store"

    /// Filename of the host-only store of the local-file fingerprints
    /// each sync job last synced.
    public static let syncFingerprintStoreFileName = "BucketeerSyncFingerprints.store"

    /// Filename of the host-only encryption key metadata store.
    /// Phase 13.15. The 256-bit key material itself lives in the
    /// Keychain under `keychainServiceEncryption`.
    public static let encryptionStoreFileName = "BucketeerEncryptionKeys.store"

    /// Filename of the encrypted-bucket list inside the App Group
    /// container. Written by the host, read by the File Provider
    /// extension — see `EncryptedBucketList`.
    public static let encryptedBucketListFileName = "EncryptedBuckets.json"

    /// `kSecAttrService` value for per-bucket BYOK encryption keys.
    /// Phase 13.15. Distinct from the connection-credential service
    /// so a Keychain Access search for one doesn't surface the other.
    public static let keychainServiceEncryption = "za.co.digitalfreedom.bucketeer.cse"
}
