import SwiftUI
import UIKit
import WebKit

private enum LeonidaMapStyle {
    static let background = Color(red: 0.035, green: 0.045, blue: 0.075)
    static let accent = Color(red: 0.30, green: 0.88, blue: 0.92)
    static let muted = Color.white.opacity(0.58)
    static let address = URL(string: "https://gtatown.com/map")!
}

/// Full-height interactive GTA VI map. Map data and marker tools are supplied by GTA Town.
struct InteractiveMapView: View {
    @State private var isLoading = true
    @State private var loadError = false
    @State private var reloadID = 0

    var body: some View {
        VStack(spacing: 0) {
            mapToolbar
            ZStack {
                GTAInteractiveWebView(reloadID: reloadID,
                                      isLoading: $isLoading,
                                      loadError: $loadError)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                if isLoading && !loadError {
                    VStack(spacing: 10) {
                        ProgressView()
                            .tint(LeonidaMapStyle.accent)
                            .scaleEffect(1.15)
                        Text("ŁADOWANIE MAPY LEONIDY")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .tracking(1.4)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    .padding(20)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .allowsHitTesting(false)
                }

                if loadError {
                    errorPanel
                }
            }
        }
        .background(LeonidaMapStyle.background)
    }

    private var mapToolbar: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("LEONIDA")
                    .font(.system(size: 17, weight: .black, design: .rounded))
                    .tracking(1.1)
                    .foregroundStyle(.white)
                Text("INTERACTIVE MAP • GTA VI")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(1.1)
                    .foregroundStyle(LeonidaMapStyle.accent)
            }
            Spacer(minLength: 4)
            Button {
                isLoading = true
                loadError = false
                reloadID += 1
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(.white.opacity(0.09), in: Circle())
            }
            .accessibilityLabel("Odśwież mapę")

            ShareLink(item: LeonidaMapStyle.address) {
                Image(systemName: "safari")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(width: 38, height: 38)
                    .background(LeonidaMapStyle.accent, in: Circle())
            }
            .accessibilityLabel("Otwórz mapę w Safari")
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 8)
        .background(LeonidaMapStyle.background)
        .overlay(alignment: .bottom) {
            Rectangle().fill(.white.opacity(0.08)).frame(height: 0.5)
        }
    }

    private var errorPanel: some View {
        VStack(spacing: 13) {
            Image(systemName: "map.fill")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(LeonidaMapStyle.accent)
            Text("MAPA NIE ODPOWIADA")
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text("Sprawdź połączenie z internetem. Możesz ponowić ładowanie albo otworzyć pełną mapę w Safari.")
                .font(.system(size: 12))
                .foregroundStyle(LeonidaMapStyle.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                isLoading = true
                loadError = false
                reloadID += 1
            } label: {
                Label("Załaduj ponownie", systemImage: "arrow.clockwise")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 17)
                    .padding(.vertical, 11)
                    .background(LeonidaMapStyle.accent, in: Capsule())
            }
            Link("Otwórz GTA Town w Safari", destination: LeonidaMapStyle.address)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding(25)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(LeonidaMapStyle.background)
    }
}

private struct GTAInteractiveWebView: UIViewRepresentable {
    let reloadID: Int
    @Binding var isLoading: Bool
    @Binding var loadError: Bool

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.035, green: 0.045, blue: 0.075, alpha: 1)
        webView.scrollView.backgroundColor = webView.backgroundColor
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.bounces = false
        webView.allowsBackForwardNavigationGestures = true
        webView.isInspectable = false
        context.coordinator.load(in: webView)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.parent = self
        if context.coordinator.lastReloadID != reloadID {
            context.coordinator.lastReloadID = reloadID
            context.coordinator.load(in: webView)
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var parent: GTAInteractiveWebView
        var lastReloadID = 0

        init(parent: GTAInteractiveWebView) { self.parent = parent }

        func load(in webView: WKWebView) {
            parent.isLoading = true
            parent.loadError = false
            var request = URLRequest(url: LeonidaMapStyle.address,
                                     cachePolicy: .returnCacheDataElseLoad,
                                     timeoutInterval: 45)
            request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1",
                             forHTTPHeaderField: "User-Agent")
            webView.load(request)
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

        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
                webView.load(URLRequest(url: url))
            }
            return nil
        }

        private func showFailure(_ error: Error) {
            if (error as NSError).code == NSURLErrorCancelled { return }
            parent.isLoading = false
            parent.loadError = true
        }
    }
}
