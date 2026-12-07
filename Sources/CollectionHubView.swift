import SwiftUI
import UIKit
import WebKit

/// Combines a researched community completion catalogue with the user's private offline notes.
struct CollectionHubView: View {
    @State private var section = "Katalog 100%"

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                sectionButton("Katalog 100%")
                sectionButton("Moje wpisy")
            }
            .padding(.horizontal, 19)
            Group {
                if section == "Katalog 100%" {
                    CollectionCatalogueWebView()
                } else {
                    FieldLibraryView(kind: .collection)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.top, 5)
    }

    private func sectionButton(_ title: String) -> some View {
        Button { section = title } label: {
            Text(title.uppercased())
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .tracking(0.7)
                .foregroundStyle(section == title ? Color.black : .white.opacity(0.7))
                .padding(.horizontal, 13)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(section == title ? Color(red: 0.30, green: 0.88, blue: 0.92) : Color.white.opacity(0.07), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

private struct CollectionCatalogueWebView: View {
    @State private var isLoading = true
    @State private var hasError = false
    @State private var reloadID = 0

    private let address = "https://mygta6map.com/en/collectibles-map/"

    var body: some View {
        ZStack {
            CollectionWebView(address: address, reloadID: reloadID, isLoading: $isLoading, hasError: $hasError)
            if isLoading && !hasError {
                ProgressView("Ładowanie katalogu kolekcji…")
                    .tint(Color(red: 0.30, green: 0.88, blue: 0.92))
                    .foregroundStyle(.white.opacity(0.75))
                    .padding(18)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
            }
            if hasError {
                VStack(spacing: 12) {
                    Image(systemName: "wifi.exclamationmark")
                        .font(.system(size: 30))
                        .foregroundStyle(Color(red: 0.30, green: 0.88, blue: 0.92))
                    Text("Nie udało się otworzyć katalogu")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("Sprawdź internet lub otwórz katalog w Safari.")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.65))
                        .multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        Button("Spróbuj ponownie") {
                            hasError = false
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

private struct CollectionWebView: UIViewRepresentable {
    let address: String
    let reloadID: Int
    @Binding var isLoading: Bool
    @Binding var hasError: Bool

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
        var parent: CollectionWebView
        var lastReloadID = 0

        init(parent: CollectionWebView) { self.parent = parent }

        func load(_ address: String, in webView: WKWebView) {
            guard let url = URL(string: address) else {
                parent.isLoading = false
                parent.hasError = true
                return
            }
            parent.isLoading = true
            parent.hasError = false
            webView.load(URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 30))
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
            parent.hasError = false
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            showFailure(error)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            showFailure(error)
        }

        private func showFailure(_ error: Error) {
            if (error as NSError).code == NSURLErrorCancelled { return }
            parent.isLoading = false
            parent.hasError = true
        }
    }
}
