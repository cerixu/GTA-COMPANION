import SwiftUI
import UIKit
import WebKit

/// Loads the GTA Fits community catalogue inside the native GTA Companion UI.
struct OnlineFitsView: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("GTA FITS")
                        .font(.system(size: 19, weight: .black, design: .rounded))
                        .tracking(1)
                        .foregroundStyle(.white)
                    Text("COMMUNITY OUTFITS")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .tracking(1.7)
                        .foregroundStyle(Color(red: 0.30, green: 0.88, blue: 0.92))
                }
                Spacer()
                Link(destination: URL(string: "https://gtafits.com")!) {
                    Image(systemName: "safari")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color(red: 0.30, green: 0.88, blue: 0.92))
                        .frame(width: 38, height: 38)
                        .background(Color.white.opacity(0.07), in: Circle())
                }
                .accessibilityLabel("Otwórz GTA Fits w Safari")
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(Color(red: 0.035, green: 0.045, blue: 0.075))

            EmbeddedWebsiteView(address: "https://gtafits.com")
        }
        .background(Color(red: 0.035, green: 0.045, blue: 0.075))
    }
}

/// A small WKWebView container with visible loading, retry, and failure states.
private struct EmbeddedWebsiteView: View {
    let address: String
    @State private var isLoading = true
    @State private var loadError = false
    @State private var reloadID = 0

    var body: some View {
        ZStack {
            WebsiteWebView(address: address, reloadID: reloadID,
                           isLoading: $isLoading, loadError: $loadError)
            if isLoading && !loadError {
                ProgressView("Ładowanie strony…")
                    .tint(Color(red: 0.30, green: 0.88, blue: 0.92))
                    .foregroundStyle(.white.opacity(0.75))
                    .padding(18)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
            }
            if loadError {
                VStack(spacing: 12) {
                    Image(systemName: "wifi.exclamationmark")
                        .font(.system(size: 30))
                        .foregroundStyle(Color(red: 0.30, green: 0.88, blue: 0.92))
                    Text("Nie udało się otworzyć GTA Fits")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("Sprawdź połączenie z internetem albo otwórz stronę w Safari.")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.65))
                        .multilineTextAlignment(.center)
                    HStack(spacing: 10) {
                        Button("Spróbuj ponownie") {
                            loadError = false
                            isLoading = true
                            reloadID += 1
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(red: 0.30, green: 0.88, blue: 0.92))
                        .foregroundStyle(.black)
                        Link("Otwórz Safari", destination: URL(string: address)!)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 0.035, green: 0.045, blue: 0.075))
            }
        }
    }
}

private struct WebsiteWebView: UIViewRepresentable {
    let address: String
    let reloadID: Int
    @Binding var isLoading: Bool
    @Binding var loadError: Bool

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.035, green: 0.045, blue: 0.075, alpha: 1)
        webView.scrollView.backgroundColor = webView.backgroundColor
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.allowsBackForwardNavigationGestures = true
        context.coordinator.load(address, in: webView)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.parent = self
        if context.coordinator.lastReloadID != reloadID {
            context.coordinator.lastReloadID = reloadID
            context.coordinator.load(address, in: webView)
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebsiteWebView
        var lastReloadID = 0

        init(parent: WebsiteWebView) { self.parent = parent }

        func load(_ address: String, in webView: WKWebView) {
            guard let url = URL(string: address) else {
                parent.isLoading = false
                parent.loadError = true
                return
            }
            parent.isLoading = true
            parent.loadError = false
            webView.load(URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad,
                                    timeoutInterval: 30))
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
            parent.loadError = false
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            showFailure(error)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            showFailure(error)
        }

        private func showFailure(_ error: Error) {
            let code = (error as NSError).code
            if code == NSURLErrorCancelled { return }
            parent.isLoading = false
            parent.loadError = true
        }
    }
}
