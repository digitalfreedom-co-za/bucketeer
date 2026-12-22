import AppKit
import BucketeerCore
import SwiftUI
import WebKit

struct SupportView: NSViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> WKWebView {
        let view = WKWebView()
        view.navigationDelegate = context.coordinator
        view.load(URLRequest(url: AppEnvironment.supportPortalURL))
        return view
    }

    func updateNSView(_ view: WKWebView, context: Context) {}

    // The intake form lives on a different host after the portal redirects.
    nonisolated static func opensExternally(_ url: URL, type: WKNavigationType) -> Bool {
        guard let scheme = url.scheme?.lowercased(), ["https", "http"].contains(scheme) else { return true }
        return type == .linkActivated && url.host()?.lowercased() != AppEnvironment.supportPortalURL.host()
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
            guard let url = action.request.url else { return .cancel }
            if SupportView.opensExternally(url, type: action.navigationType) {
                NSWorkspace.shared.open(url)
                return .cancel
            }
            if action.targetFrame == nil {
                webView.load(action.request)
                return .cancel
            }
            return .allow
        }
    }
}
