//
//  AboutWindow.swift
//  Bucketeer
//
//  Created by Marcel R. G. Berger on 23.05.26.
//

import AppKit
import BucketeerCore
import SwiftUI

extension Notification.Name {
    /// Posted (with an `AboutWindow.Section` object) to open the About
    /// window at a specific tab — used by the paywall's EULA / Privacy
    /// footer links.
    static let showBucketeerAboutSection = Notification.Name("bucketeer.showAboutSection")
}

struct AboutWindow: View {
    @State private var showsBuildInfo = false
    @State private var selectedSection: Section = .about

    enum Section: String, CaseIterable, Identifiable {
        case about
        case license
        case eula
        case privacy
        case openSource
        case impressum

        var id: String { rawValue }
        var label: LocalizedStringKey {
            switch self {
            case .about:      return "about.section.about"
            case .license:    return "about.section.license"
            case .eula:       return "about.section.eula"
            case .privacy:    return "about.section.privacy"
            case .openSource: return "about.section.openSource"
            case .impressum:  return "about.section.impressum"
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Picker("", selection: $selectedSection) {
                ForEach(Section.allCases) { section in
                    Text(section.label).tag(section)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal)
            .padding(.bottom, 10)

            Divider()

            ScrollView {
                content
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
        }
        .frame(width: 760, height: 620)
        .onReceive(
            NotificationCenter.default.publisher(for: .showBucketeerAboutSection)
        ) { note in
            if let section = note.object as? Section {
                selectedSection = section
            }
        }
    }

    private var buildSource: String {
        guard let branch = Bundle.main.object(forInfoDictionaryKey: "BuildBranch") as? String,
              !branch.isEmpty else { return "local build" }
        guard let commit = Bundle.main.object(forInfoDictionaryKey: "BuildCommit") as? String,
              !commit.isEmpty else { return branch }
        return "\(branch) · \(commit)"
    }

    // MARK: - Header

    @ViewBuilder
    private var header: some View {
        HStack(alignment: .center, spacing: 18) {
            Image(nsImage: NSApp.applicationIconImage ?? NSImage())
                .resizable()
                .interpolation(.high)
                .frame(width: 96, height: 96)
                .onTapGesture(count: 2) { showsBuildInfo.toggle() }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(appName)
                    .font(.title)
                    .bold()
                Text("about.version.\(version).build.\(build)")
                    .foregroundStyle(.secondary)
                    .font(.callout)
                if showsBuildInfo {
                    Text(verbatim: "Build: " + buildSource)
                        .font(.caption.monospaced())
                }
                Text(copyright)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack(spacing: 12) {
                    Link("about.link.website",
                         destination: URL(string: "https://digitalfreedom.co.za")!)
                    Link("about.link.github",
                         destination: URL(string: "https://github.com/digitalfreedom-co-za/bucketeer")!)
                    Link("about.link.issues",
                         destination: AppEnvironment.supportPortalURL)
                }
                .font(.callout)
                .foregroundStyle(Color.accentInk)
            }
            Spacer(minLength: 0)
        }
        .padding(20)
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        switch selectedSection {
        case .about:
            aboutBody
        case .license:
            MarkdownView(text: loadMarkdown(named: "LICENSE"))
        case .eula:
            MarkdownView(text: loadMarkdown(named: "EULA"))
        case .privacy:
            MarkdownView(text: loadMarkdown(named: "PRIVACY_POLICY"))
        case .openSource:
            MarkdownView(text: loadMarkdown(named: "OPEN_SOURCE_NOTICES"))
        case .impressum:
            MarkdownView(text: loadMarkdown(named: "IMPRESSUM"))
        }
    }

    private var aboutBody: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("about.tagline")
                .font(.body)

            Text("about.publisher.title")
                .font(.headline)
                .padding(.top, 6)
            VStack(alignment: .leading, spacing: 2) {
                Text("about.publisher.entity")
                Text(verbatim: "30 N Gould St, Ste N, Sheridan, WY 82801, United States")
                    .foregroundStyle(.secondary)
                Text("about.publisher.legalForm")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }

            Text("about.contact.title")
                .font(.headline)
                .padding(.top, 6)
            VStack(alignment: .leading, spacing: 4) {
                Link("hello@digitalfreedom.co.za",
                     destination: URL(string: "mailto:hello@digitalfreedom.co.za")!)
                Link("data-protection@digitalfreedom.co.za",
                     destination: URL(string: "mailto:data-protection@digitalfreedom.co.za")!)
            }

            Text("about.legal.summary")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.top, 8)
        }
    }

    // MARK: - Bundle helpers

    private var appName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? "Bucketeer"
    }
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }
    private var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    }
    private var copyright: String {
        Bundle.main.object(forInfoDictionaryKey: "NSHumanReadableCopyright") as? String
            ?? "© 2026 DigitalFreedom Global LLC"
    }

    /// Prefers the translation in the user's language (e.g. EULA.de.md)
    /// and falls back to the unsuffixed English document.
    private func loadMarkdown(named name: String) -> String {
        let localized = Locale.current.language.languageCode.map { "\(name).\($0.identifier)" }
        for resource in [localized, name].compactMap({ $0 }) {
            if let url = Bundle.main.url(forResource: resource, withExtension: "md"),
               let text = try? String(contentsOf: url, encoding: .utf8) {
                return text
            }
        }
        return fallback(name)
    }

    private func fallback(_ name: String) -> String {
        String(localized: "about.markdown.missing",
               defaultValue: "Document \(name).md is not bundled in this build.")
    }
}
