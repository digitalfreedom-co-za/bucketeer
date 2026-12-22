//
//  PaywallSheet.swift
//  Bucketeer
//
//  Created by Marcel R. G. Berger on 23.05.26.
//

import SwiftUI
import StoreKit
import BucketeerCore

/// Single-page upsell shown when a Free user reaches a gated feature
/// (mount, sync, cross-account copy, menubar) or opens Settings → Pro.
/// One paid product, one price, one button — no funnel, no nag. Users
/// who never claimed the trial also see the trial terms and a
/// "Start trial" button.
struct PaywallSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openWindow) private var openWindow
    @Environment(AppContainer.self) private var container

    /// Optional context — when present we lead with the feature the
    /// user just tried to access ("Unlock Mount to use this").
    let feature: EntitlementManager.ProFeature?

    @State private var purchaseError: String?

    var body: some View {
        ViewThatFits(in: .vertical) {
            offers
            ScrollView { offers }
        }
        .frame(width: 480)
        .frame(maxHeight: 640)
    }

    private var offers: some View {
        VStack(spacing: 18) {
            header
            bulletList
            priceCard
            trialCard
            footer
        }
        .padding(24)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var header: some View {
        HStack(spacing: 14) {
            BucketeerIcon(size: 76)
            VStack(alignment: .leading, spacing: 4) {
                Text("paywall.title")
                    .font(.title.bold())
                    .accessibilityAddTraits(.isHeader)
                Group {
                    if let feature {
                        Text(LocalizedStringKey(feature.localizedKey))
                    } else if case .trial(let days) = container.entitlementManager.state {
                        Text("paywall.trial.remaining \(days)")
                    } else {
                        Text("paywall.subtitle")
                    }
                }
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var bulletList: some View {
        VStack(alignment: .leading, spacing: 12) {
            bullet("paywall.bullet.mount", icon: "externaldrive.badge.plus")
            bullet("paywall.bullet.sync", icon: "arrow.triangle.2.circlepath")
            bullet("paywall.bullet.crossAccount", icon: "rectangle.2.swap")
            bullet("paywall.bullet.menubar", icon: "menubar.rectangle")
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.honey.opacity(0.09), in: RoundedRectangle(cornerRadius: 16))
    }

    private func bullet(_ key: LocalizedStringKey, icon: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.accentInk)
                .frame(width: 22)
                .accessibilityHidden(true)
            Text(key)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var priceCard: some View {
        let entitlement = container.entitlementManager
        return VStack(spacing: 8) {
            Button {
                Task { await purchase() }
            } label: {
                Group {
                    if let product = entitlement.product {
                        Text("paywall.button.buy \(product.displayPrice)")
                    } else {
                        Text("paywall.button.buy.fallback")
                    }
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
            }
            .buttonStyle(.honeyProminent)
            .controlSize(.large)
            .disabled(entitlement.purchaseInProgress)

            Text("paywall.button.subtitle")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    /// Show the trial only once both products supply the complete terms.
    @ViewBuilder
    private var trialCard: some View {
        let entitlement = container.entitlementManager
        if entitlement.isTrialAvailable,
           entitlement.trialProduct != nil,
           let lifetime = entitlement.product {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    Text("paywall.trial.title \(ProAccessResolver.trialLengthDays)")
                        .font(.headline)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button("paywall.trial.start") {
                        Task { await startTrial() }
                    }
                    .controlSize(.large)
                    .fixedSize()
                    .disabled(entitlement.purchaseInProgress)
                }
                Text("paywall.trial.terms \(ProAccessResolver.trialLengthDays) \(lifetime.displayPrice)")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.background.secondary, in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private var footer: some View {
        VStack(spacing: 10) {
            if let purchaseError {
                Text(purchaseError)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 16) {
                Button("paywall.button.restore") {
                    Task { await restore() }
                }
                .disabled(container.entitlementManager.purchaseInProgress)
                RedeemCodeButton()
            }
            .buttonStyle(.borderless)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    legalLinks
                    Spacer(minLength: 0)
                    cancelButton
                }
                VStack(spacing: 8) {
                    legalLinks
                    cancelButton
                }
            }
        }
    }

    private var legalLinks: some View {
        HStack(spacing: 12) {
            Button("paywall.link.eula") { openAboutSection(.eula) }
            Button("paywall.link.privacy") { openAboutSection(.privacy) }
            Button("paywall.link.refund") {
                if let url = URL(string: "https://reportaproblem.apple.com") {
                    NSWorkspace.shared.open(url)
                }
            }
        }
        .buttonStyle(.link)
        .font(.callout)
        .foregroundStyle(Color.accentInk)
    }

    private var cancelButton: some View {
        Button("action.cancel") { dismiss() }
            .buttonStyle(.borderless)
            .foregroundStyle(.primary)
            .keyboardShortcut(.cancelAction)
    }

    // MARK: - Actions

    /// Open the About window on a specific legal section. The paywall
    /// sheet stays up — the About window comes to the front so the
    /// user can read and come back.
    private func openAboutSection(_ section: AboutWindow.Section) {
        openWindow(id: "about")
        // Post async so the window exists before the section switch
        // lands — onReceive subscribes on first render.
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: .showBucketeerAboutSection,
                object: section
            )
        }
    }

    private func purchase() async {
        purchaseError = nil
        do {
            try await container.entitlementManager.purchasePro()
            if case .pro = container.entitlementManager.state {
                dismiss()
            }
        } catch let error as EntitlementManager.EntitlementError {
            purchaseError = error.errorDescription
        } catch {
            purchaseError = error.localizedDescription
        }
    }

    private func startTrial() async {
        purchaseError = nil
        do {
            try await container.entitlementManager.startTrial()
            if case .trial = container.entitlementManager.state {
                dismiss()
            }
        } catch let error as EntitlementManager.EntitlementError {
            purchaseError = error.errorDescription
        } catch {
            purchaseError = error.localizedDescription
        }
    }

    private func restore() async {
        purchaseError = nil
        do {
            try await container.entitlementManager.restorePurchases()
            // A restored running trial unlocks Pro as well.
            if container.entitlementManager.state != .free {
                dismiss()
            }
        } catch let error as EntitlementManager.EntitlementError {
            purchaseError = error.errorDescription
        } catch {
            purchaseError = error.localizedDescription
        }
    }
}
