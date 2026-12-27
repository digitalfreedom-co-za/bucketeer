//
//  AddEditAccountSheet.swift
//  Bucketeer
//
//  Created by Marcel R. G. Berger on 22.05.26.
//

import SwiftUI
import LocalAuthentication
import BucketeerCore

struct AddEditAccountSheet: View {
    enum Mode: Equatable {
        case create
        case edit(S3Account)
    }

    let mode: Mode
    /// Returns `nil` on success; an error to surface inline on failure.
    let onSave: @MainActor (S3Account, AccountCredentials) async -> BucketeerError?
    /// Returns `nil` on a successful connection, an error otherwise.
    /// Optional: when omitted the Test Connection button is hidden.
    var onTest: (@MainActor (S3Account, AccountCredentials) async -> BucketeerError?)?
    /// Returns the stored credentials for an account. Throws
    /// `credentialsMissing` when none are stored and the real Keychain
    /// error otherwise. Required for the "Reveal stored secret" flow in
    /// edit mode.
    var onLoadCredentials: (@MainActor (UUID) async throws -> AccountCredentials)?

    @Environment(\.dismiss) private var dismiss

    // Seeded in `init`, not on appear: a provider set after the first
    // render would fire `onChange(of: provider)` and replace the stored
    // region and addressing style with the provider defaults.
    @State private var name: String
    @State private var provider: S3Provider
    @State private var region: String
    @State private var endpointOverride: String
    @State private var accountIdentifier: String
    @State private var defaultBucket: String
    @State private var usesPathStyle: Bool
    @State private var accessKey: String = ""
    @State private var secretKey: String = ""
    @State private var sessionToken: String = ""
    @State private var showAdvanced: Bool = false
    @State private var isSaving: Bool = false
    @State private var saveError: String?
    @State private var isTesting: Bool = false
    @State private var testResult: TestResult?
    @State private var isRevealing: Bool = false
    @State private var revealError: String?
    @State private var secretsRevealed: Bool = false
    // Keep only field availability. Showing the actual values requires authentication.
    @State private var storedKeys: (access: Bool, secret: Bool)?

    init(
        mode: Mode,
        onSave: @escaping @MainActor (S3Account, AccountCredentials) async -> BucketeerError?,
        onTest: (@MainActor (S3Account, AccountCredentials) async -> BucketeerError?)? = nil,
        onLoadCredentials: (@MainActor (UUID) async throws -> AccountCredentials)? = nil
    ) {
        self.mode = mode
        self.onSave = onSave
        self.onTest = onTest
        self.onLoadCredentials = onLoadCredentials
        switch mode {
        case .edit(let account):
            // Secret material (access key, secret key, session token)
            // stays blank — the user authenticates via Touch ID /
            // password (see `revealStoredCredentials`) to fill it, or
            // leaves it blank and the Keychain values are kept on save.
            _name = State(initialValue: account.name)
            _provider = State(initialValue: account.provider)
            _region = State(initialValue: account.region)
            _endpointOverride = State(initialValue: account.endpointOverride?.absoluteString ?? "")
            _accountIdentifier = State(initialValue: account.accountID ?? "")
            _defaultBucket = State(initialValue: account.defaultBucket ?? "")
            _usesPathStyle = State(initialValue: account.usesPathStyle)
        case .create:
            let provider = S3Provider.awsS3
            _name = State(initialValue: "")
            _provider = State(initialValue: provider)
            _region = State(initialValue: provider.defaultRegion)
            _endpointOverride = State(initialValue: "")
            _accountIdentifier = State(initialValue: "")
            _defaultBucket = State(initialValue: "")
            _usesPathStyle = State(initialValue: provider.usesPathStyleByDefault)
        }
    }

    private var storedCredentialsMissing: Bool {
        guard let storedKeys else { return false }
        return !storedKeys.secret || (!provider.hidesAccessKeyField && !storedKeys.access)
    }

    private enum TestResult: Equatable {
        case success
        case failure(String)
    }

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    private var existingAccount: S3Account? {
        if case .edit(let account) = mode { return account }
        return nil
    }

    private var isSaveDisabled: Bool {
        if isSaving { return true }
        let nameOK = !name.trimmingCharacters(in: .whitespaces).isEmpty
        if isEditing && onLoadCredentials != nil && storedKeys == nil { return true }
        let credsOK = (isEditing && !storedCredentialsMissing) ||
            (!AccountListViewModel.isBlank(secretKey) &&
                (provider.hidesAccessKeyField || !AccountListViewModel.isBlank(accessKey)))
        let regionOK = provider.hidesRegionPicker
            || !region.trimmingCharacters(in: .whitespaces).isEmpty
        let accountIDOK = !provider.requiresAccountID
            || !accountIdentifier.trimmingCharacters(in: .whitespaces).isEmpty
        // requiresEndpointOverride is strict (Custom); supportsOptionalEndpointOverride
        // accepts a blank value and falls back to the provider default at save time.
        let endpointOK: Bool
        if provider.requiresEndpointOverride {
            endpointOK = Self.parseEndpoint(endpointOverride) != nil
        } else if provider.supportsOptionalEndpointOverride {
            let trimmed = endpointOverride.trimmingCharacters(in: .whitespaces)
            endpointOK = trimmed.isEmpty || Self.parseEndpoint(trimmed) != nil
        } else {
            endpointOK = true
        }
        return !(nameOK && credsOK && regionOK && accountIDOK && endpointOK)
    }

    var body: some View {
        NavigationStack {
            Form {
                connectionSection
                credentialsSection
                advancedSection
                if let saveError {
                    Section {
                        Label(saveError, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                    }
                }
                if let testResult {
                    Section {
                        switch testResult {
                        case .success:
                            Label("account.test.success", systemImage: "checkmark.seal.fill")
                                .foregroundStyle(.green)
                        case .failure(let message):
                            Label(message, systemImage: "xmark.octagon.fill")
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle(isEditing ? "account.edit" : "account.add")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("action.cancel") { dismiss() }
                        .disabled(isSaving)
                }
                if onTest != nil {
                    ToolbarItem(placement: .primaryAction) {
                        Button("account.action.testConnection") { testConnection() }
                            .disabled(isSaveDisabled || isTesting)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("action.save") { commit() }
                        .disabled(isSaveDisabled)
                        .keyboardShortcut(.defaultAction)
                }
            }
            .overlay {
                if isSaving || isRevealing {
                    ProgressView()
                        .controlSize(.large)
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .task { await checkStoredCredentials() }
        }
        .frame(minWidth: 520, minHeight: 600)
    }

    // MARK: - Sections

    @ViewBuilder
    private var connectionSection: some View {
        Section("account.section.connection") {
            TextField("account.field.name", text: $name)
                .textContentType(.nickname)

            providerPicker
                .onChange(of: provider) { _, newValue in
                    applyProviderDefaults(for: newValue)
                }

            if !provider.hidesRegionPicker {
                if let regions = provider.fixedRegions {
                    Picker("account.field.region", selection: $region) {
                        ForEach(regions, id: \.self) { Text($0).tag($0) }
                    }
                } else {
                    TextField("account.field.region", text: $region)
                }
            }

            if provider.requiresAccountID {
                TextField(
                    LocalizedStringKey(provider.accountIDFieldLabelKey),
                    text: $accountIdentifier
                )
                .textContentType(.username)
                .autocorrectionDisabled()
            }

            if provider.requiresEndpointOverride {
                TextField("account.field.endpoint", text: $endpointOverride)
                    .textContentType(.URL)
                    .autocorrectionDisabled()
            } else if provider.supportsOptionalEndpointOverride {
                TextField(
                    LocalizedStringKey(provider.endpointPlaceholderKey),
                    text: $endpointOverride
                )
                .textContentType(.URL)
                .autocorrectionDisabled()
            }
            if Self.isUnencrypted(endpointOverride) {
                Label("account.endpoint.httpWarning", systemImage: "exclamationmark.triangle")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }

            // Keys scoped to one bucket may not list buckets; with a
            // name the account checks and shows only that bucket.
            if provider.family == .s3 {
                TextField("account.field.bucket", text: $defaultBucket)
                    .autocorrectionDisabled()
                Text("account.note.bucket")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    /// An http:// endpoint is allowed (local MinIO, test servers), but
    /// its traffic is not protected by TLS; say so where it is entered.
    static func isUnencrypted(_ endpoint: String) -> Bool {
        parseEndpoint(endpoint)?.scheme?.lowercased() == "http"
    }

    @ViewBuilder
    private var credentialsSection: some View {
        Section("account.section.credentials") {
            if !provider.hidesAccessKeyField {
                TextField("account.field.accessKey", text: $accessKey)
                    .textContentType(.username)
                    .autocorrectionDisabled()
            }
            RevealableSecureField(
                label: LocalizedStringKey(provider.secretKeyFieldLabelKey),
                text: $secretKey
            )

            if isEditing && storedCredentialsMissing {
                Label(
                    BucketeerError.credentialsMissing.errorDescription ?? "",
                    systemImage: "key.slash"
                )
                .font(.footnote)
                .foregroundStyle(.orange)
            }

            if isEditing && storedKeys != nil && !secretsRevealed && !storedCredentialsMissing && onLoadCredentials != nil {
                Button {
                    Task { await revealStoredCredentials() }
                } label: {
                    Label("account.action.revealStoredCredentials",
                          systemImage: "touchid")
                }
                .disabled(isRevealing)
            }

            if isEditing && storedKeys != nil && !secretsRevealed && !storedCredentialsMissing {
                Text("account.note.credentialsKept")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else if isEditing && secretsRevealed {
                Text("account.note.credentialsRevealed")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if let revealError {
                Label(revealError, systemImage: "lock.trianglebadge.exclamationmark")
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
    }

    @ViewBuilder
    private var advancedSection: some View {
        Section {
            DisclosureGroup(isExpanded: $showAdvanced) {
                RevealableSecureField(
                    label: "account.field.sessionToken",
                    text: $sessionToken
                )
                if provider.supportsPathStyleToggle {
                    Toggle("account.field.usePathStyle", isOn: $usesPathStyle)
                }
            } label: {
                Text("account.section.advanced")
            }
        }
    }

    @ViewBuilder
    private var providerPicker: some View {
        if isEditing {
            Picker("account.field.provider", selection: $provider) {
                ForEach(S3Provider.allCases, id: \.self) { option in
                    Label(option.localizedDisplayName, systemImage: option.iconSystemName).tag(option)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text("account.field.provider")
                    .accessibilityHidden(true)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                    ForEach(S3Provider.allCases, id: \.self) { option in
                        let selected = option == provider
                        Button {
                            provider = option
                        } label: {
                            VStack(spacing: 5) {
                                Image(systemName: option.iconSystemName)
                                    .font(.title3)
                                    .foregroundStyle(.accentInk)
                                    .accessibilityHidden(true)
                                Text(option.localizedDisplayName)
                                    .font(.callout.weight(selected ? .semibold : .regular))
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .padding(4)
                            .background(selected ? Color.honey.opacity(0.16) : Color.secondary.opacity(0.06),
                                        in: RoundedRectangle(cornerRadius: 10))
                            .overlay {
                                if selected {
                                    RoundedRectangle(cornerRadius: 10).stroke(.accentInk, lineWidth: 1.5)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel("account.field.provider")
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Behaviour

    private func applyProviderDefaults(for newProvider: S3Provider) {
        if let fixed = newProvider.fixedRegions {
            if !fixed.contains(region) {
                region = newProvider.defaultRegion
            }
        } else {
            region = newProvider.defaultRegion
        }
        usesPathStyle = newProvider.usesPathStyleByDefault
    }

    private func checkStoredCredentials() async {
        guard let existing = existingAccount, let onLoadCredentials else { return }
        do {
            let stored = try await onLoadCredentials(existing.id)
            storedKeys = (!AccountListViewModel.isBlank(stored.accessKey), !AccountListViewModel.isBlank(stored.secretKey))
        } catch BucketeerError.credentialsMissing {
            storedKeys = (false, false)
        } catch {
            saveError = error.localizedDescription
        }
    }

    /// Authenticates the user via LocalAuthentication and, on success,
    /// loads the existing credentials into the form fields. If the
    /// device has no biometrics and no password set, the lookup runs
    /// straight away.
    private func revealStoredCredentials() async {
        guard let existing = existingAccount,
              let onLoadCredentials else { return }
        isRevealing = true
        revealError = nil
        defer { isRevealing = false }

        let context = LAContext()
        context.localizedFallbackTitle = String(
            localized: "account.action.revealSecret.fallback",
            defaultValue: "Use Password"
        )
        var laError: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &laError) {
            do {
                try await context.evaluatePolicy(
                    .deviceOwnerAuthentication,
                    localizedReason: String(
                        localized: "account.action.revealSecret.reason",
                        defaultValue: "Reveal the stored secret access key"
                    )
                )
            } catch let error as LAError where error.code == .userCancel
                                              || error.code == .systemCancel
                                              || error.code == .appCancel {
                return
            } catch {
                revealError = error.localizedDescription
                return
            }
        } else if (laError as? LAError)?.code != .passcodeNotSet {
            // The policy could not be evaluated for a reason other
            // than "this Mac has no password at all". Falling through
            // here would reveal the secret without any challenge, so
            // treat every other evaluation failure as a denial. The
            // no-password case still reveals directly — there is no
            // credential the system could challenge for.
            revealError = String(
                localized: "account.action.revealSecret.unavailable",
                defaultValue: "Authentication is unavailable right now, so the stored credentials stay hidden."
            )
            return
        }

        let credentials: AccountCredentials
        do {
            credentials = try await onLoadCredentials(existing.id)
        } catch BucketeerError.credentialsMissing {
            revealError = String(
                localized: "account.action.revealSecret.notFound",
                defaultValue: "No stored credentials were found for this account."
            )
            return
        } catch {
            revealError = error.localizedDescription
            return
        }
        accessKey = credentials.accessKey
        secretKey = credentials.secretKey
        sessionToken = credentials.sessionToken ?? ""
        secretsRevealed = true
    }

    private func testConnection() {
        guard let onTest else { return }
        let (account, credentials) = buildPayload()
        testResult = nil
        isTesting = true
        Task {
            let result = await onTest(account, credentials)
            if let result {
                testResult = .failure(
                    result.errorDescription
                    ?? String(localized: "error.unknown",
                              defaultValue: "Unexpected error.")
                )
            } else {
                testResult = .success
            }
            isTesting = false
        }
    }

    private func buildPayload() -> (S3Account, AccountCredentials) {
        let trimmedEndpoint = endpointOverride.trimmingCharacters(in: .whitespaces)
        let endpoint: URL? = {
            if provider.requiresEndpointOverride {
                return Self.parseEndpoint(trimmedEndpoint)
            }
            if provider.supportsOptionalEndpointOverride {
                return trimmedEndpoint.isEmpty
                    ? nil
                    : Self.parseEndpoint(trimmedEndpoint)
            }
            return nil
        }()
        let cleanedAccountID: String? = provider.requiresAccountID
            ? accountIdentifier.trimmingCharacters(in: .whitespaces)
            : nil
        let resolvedRegion = provider.hidesRegionPicker
            ? provider.defaultRegion
            : region.trimmingCharacters(in: .whitespaces)
        let account = S3Account(
            id: existingAccount?.id ?? UUID(),
            name: name.trimmingCharacters(in: .whitespaces),
            provider: provider,
            region: resolvedRegion,
            endpointOverride: endpoint,
            accountID: cleanedAccountID,
            defaultBucket: defaultBucket.trimmingCharacters(in: .whitespaces).nilIfEmpty,
            usesPathStyle: usesPathStyle,
            lastUsedAt: existingAccount?.lastUsedAt
        )
        // Azure mirrors the storage-account name into the Keychain's
        // accessKey slot so the signer can derive both fields from the
        // Keychain alone. Other providers use the user-entered accessKey.
        let resolvedAccessKey: String = provider.hidesAccessKeyField
            ? (cleanedAccountID ?? "")
            : accessKey.trimmingCharacters(in: .whitespaces)
        let credentials = AccountCredentials(
            accessKey: resolvedAccessKey,
            secretKey: secretKey,
            sessionToken: sessionToken.isEmpty ? nil : sessionToken
        )
        return (account, credentials)
    }

    private func performSave() {
        let (account, credentials) = buildPayload()
        isSaving = true
        saveError = nil
        Task {
            if let failure = await onSave(account, credentials) {
                saveError = failure.errorDescription
                    ?? String(localized: "error.unknown",
                              defaultValue: "Unexpected error.")
                isSaving = false
            } else {
                dismiss()
            }
        }
    }

    private func commit() { performSave() }

    /// Returns a valid HTTP/HTTPS URL with a non-empty host, or nil.
    static func parseEndpoint(_ string: String) -> URL? {
        let trimmed = string.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty,
              let url = URL(string: trimmed),
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = url.host(percentEncoded: false),
              !host.isEmpty
        else { return nil }
        return url
    }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}

/// Secret-style text field that toggles between obfuscated and plain
/// text via a trailing eye button. The plaintext mode lets the user
/// verify what they typed (create flow) or read the credential just
/// revealed via Touch ID (edit flow).
private struct RevealableSecureField: View {
    let label: LocalizedStringKey
    @Binding var text: String
    @State private var isPlain: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            Group {
                if isPlain {
                    TextField(label, text: $text)
                        .textContentType(.password)
                        .autocorrectionDisabled()
                } else {
                    SecureField(label, text: $text)
                        .textContentType(.password)
                }
            }
            Button {
                isPlain.toggle()
            } label: {
                Image(systemName: isPlain ? "eye.slash.fill" : "eye")
                    .foregroundStyle(.secondary)
                    .frame(width: 18, height: 18)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .help(isPlain ? "account.action.hideSecret" : "account.action.showSecret")
            .disabled(text.isEmpty)
        }
    }
}
