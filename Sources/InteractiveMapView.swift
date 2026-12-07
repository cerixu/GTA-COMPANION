import SwiftUI
import UIKit
import WebKit

/// Displays the full interactive Leonida map inside GTA Companion.
/// The map, marker catalogue, filters and progress tracker are provided by GTA Town.
struct InteractiveMapView: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("LEONIDA")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                        .tracking(1.2)
                        .foregroundStyle(.white)
                    Text("INTERACTIVE MAP")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(2)
                        .foregroundStyle(Color(red: 0.30, green: 0.88, blue: 0.92))
                }
                Spacer()
                Text("GTA VI")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.55))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(Color(red: 0.035, green: 0.045, blue: 0.075))

            MapWebsiteView()
        }
        .background(Color(red: 0.035, green: 0.045, blue: 0.075))
    }
}

private struct MapWebsiteView: View {
    @State private var isLoading = true
    @State private var loadError = false
    @State private var reloadID = 0

    var body: some View {
        ZStack {
            GTAWebMap(reloadID: reloadID, isLoading: $isLoading, loadError: $loadError)
            if isLoading && !loadError {
                ProgressView("Ładowanie mapy…")
                    .tint(Color(red: 0.30, green: 0.88, blue: 0.92))
                    .foregroundStyle(.white.opacity(0.75))
                    .padding(18)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
            }
            if loadError {
                VStack(spacing: 12) {
                    Image(systemName: "map")
                        .font(.system(size: 30))
                        .foregroundStyle(Color(red: 0.30, green: 0.88, blue: 0.92))
                    Text("Nie udało się załadować mapy")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("Mapa GTA Town wymaga połączenia z internetem.")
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
                        Link("Otwórz Safari", destination: URL(string: "https://gtatown.com/map")!)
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

private struct GTAWebMap: UIViewRepresentable {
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

    final class Coordinator: NSObject, WKNavigationDelegate {
        var parent: GTAWebMap
        var lastReloadID = 0

        init(parent: GTAWebMap) { self.parent = parent }

        func load(in webView: WKWebView) {
            parent.isLoading = true
            parent.loadError = false
            webView.load(URLRequest(url: URL(string: "https://gtatown.com/map")!,
                                    cachePolicy: .returnCacheDataElseLoad,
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
