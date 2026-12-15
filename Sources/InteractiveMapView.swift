import SwiftUI
import WebKit
import UIKit

private enum CompanionMapStyle {
    static let background = Color(red: 0.035, green: 0.045, blue: 0.075)
    static let panel = Color(red: 0.075, green: 0.085, blue: 0.12)
    static let accent = Color(red: 0.30, green: 0.88, blue: 0.92)
    static let muted = Color.white.opacity(0.55)
    static let mapURL = URL(string: "https://gtatown.com/pl/map")!
}

struct InteractiveMapView: View {
    @Environment(\.openURL) private var openURL
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var reloadToken = 0

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                mapHeader
                    .frame(height: 54)

                ZStack {
                    CompanionMapStyle.background

                    CompanionMapWebView(
                        isLoading: $isLoading,
                        errorMessage: $errorMessage,
                        reloadToken: $reloadToken
                    )
                    .frame(
                        width: geometry.size.width,
                        height: max(1, geometry.size.height - 54)
                    )

                    if let message = errorMessage {
                        errorPanel(message)
                    } else if isLoading {
                        loadingPanel
                    }
                }
                .frame(
                    width: geometry.size.width,
                    height: max(1, geometry.size.height - 54)
                )
                .clipped()
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(CompanionMapStyle.background)
        }
        .background(CompanionMapStyle.background.ignoresSafeArea())
    }

    private var mapHeader: some View {
        HStack(spacing: 11) {
            VStack(alignment: .leading, spacing: 3) {
                Text("LEONIDA")
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .tracking(1.3)
                    .foregroundStyle(.white)
                Text("MAPA INTERAKTYWNA • WARSTWY • TRASY")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(0.7)
                    .foregroundStyle(CompanionMapStyle.accent)
            }
            Spacer(minLength: 4)
            Button {
                openURL(CompanionMapStyle.mapURL)
            } label: {
                Image(systemName: "safari")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(.white.opacity(0.07), in: Circle())
            }
            .accessibilityLabel("Otwórz mapę w Safari")

            Button {
                errorMessage = nil
                isLoading = true
                reloadToken += 1
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(width: 38, height: 38)
                    .background(CompanionMapStyle.accent, in: Circle())
            }
            .accessibilityLabel("Odśwież mapę")
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(CompanionMapStyle.background)
        .overlay(alignment: .bottom) {
            Rectangle().fill(.white.opacity(0.07)).frame(height: 0.5)
        }
    }

    private var loadingPanel: some View {
        VStack(spacing: 9) {
            ProgressView().tint(CompanionMapStyle.accent)
            Text("ŁADOWANIE MAPY LEONIDY")
                .font(.system(size: 9, weight: .black, design: .monospaced))
                .tracking(1.2)
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding(16)
        .background(CompanionMapStyle.panel.opacity(0.94), in: RoundedRectangle(cornerRadius: 15))
        .allowsHitTesting(false)
    }

    private func errorPanel(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "map")
                .font(.system(size: 30, weight: .light))
                .foregroundStyle(CompanionMapStyle.accent)
            Text("Nie udało się otworzyć mapy")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(message)
                .font(.system(size: 11))
                .foregroundStyle(CompanionMapStyle.muted)
                .multilineTextAlignment(.center)
            Button {
                errorMessage = nil
                isLoading = true
                reloadToken += 1
            } label: {
                Label("Spróbuj ponownie", systemImage: "arrow.clockwise")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .background(CompanionMapStyle.accent, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(22)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(CompanionMapStyle.background.opacity(0.96))
    }
}

private struct CompanionMapWebView: UIViewRepresentable {
    @Binding var isLoading: Bool
    @Binding var errorMessage: String?
    @Binding var reloadToken: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(
            onLoadingChanged: { loading in isLoading = loading },
            onError: { message in errorMessage = message },
            reloadToken: reloadToken
        )
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        let viewportFix = """
        (function() {
          function repairMapViewport() {
            var viewport = document.querySelector('meta[name="viewport"]');
            if (!viewport) {
              viewport = document.createElement('meta');
              viewport.name = 'viewport';
              document.head.appendChild(viewport);
            }
            viewport.content = 'width=device-width, initial-scale=1, maximum-scale=1, viewport-fit=cover';
            document.documentElement.style.width = '100%';
            document.documentElement.style.minWidth = '0';
            document.documentElement.style.height = '100%';
            document.body.style.width = '100%';
            document.body.style.minWidth = '0';
            document.body.style.height = '100%';
            document.body.style.minHeight = '100%';
            document.body.style.margin = '0';
            document.body.style.overflowX = 'hidden';

            var selectors = ['#map', '#map-container', '.map-container', '.map-wrap', '[data-map-container]'];
            var mapRoot = null;
            selectors.some(function(selector) {
              var node = document.querySelector(selector);
              if (node && node.getBoundingClientRect().width > window.innerWidth * 0.55) {
                mapRoot = node;
                return true;
              }
              return false;
            });
            if (!mapRoot) {
              var canvas = document.querySelector('canvas');
              var node = canvas;
              for (var depth = 0; node && depth < 5; depth++, node = node.parentElement) {
                if (node.getBoundingClientRect().width > window.innerWidth * 0.7 &&
                    node.getBoundingClientRect().height > 120) {
                  mapRoot = node;
                  if (depth >= 2) break;
                }
              }
            }
            if (mapRoot) {
              mapRoot.style.setProperty('position', 'fixed', 'important');
              mapRoot.style.setProperty('inset', '0', 'important');
              mapRoot.style.setProperty('width', '100%', 'important');
              mapRoot.style.setProperty('height', '100%', 'important');
              mapRoot.style.setProperty('min-height', '100%', 'important');
              mapRoot.style.setProperty('max-width', '100%', 'important');
              mapRoot.style.setProperty('aspect-ratio', 'auto', 'important');
              mapRoot.querySelectorAll('canvas').forEach(function(canvas) {
                canvas.style.setProperty('display', 'block', 'important');
                canvas.style.setProperty('width', '100%', 'important');
                canvas.style.setProperty('height', '100%', 'important');
                canvas.style.setProperty('max-width', '100%', 'important');
              });
            }
            window.dispatchEvent(new Event('resize'));
          }
          repairMapViewport();
          window.addEventListener('load', repairMapViewport);
          setTimeout(repairMapViewport, 250);
          setTimeout(repairMapViewport, 1000);
        })();
        """
        let script = WKUserScript(
            source: viewportFix,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        )
        configuration.userContentController.addUserScript(script)

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.backgroundColor = UIColor(red: 0.035, green: 0.045, blue: 0.075, alpha: 1)
        webView.isOpaque = false
        webView.scrollView.backgroundColor = webView.backgroundColor
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.keyboardDismissMode = .onDrag
        webView.scrollView.alwaysBounceVertical = false
        webView.scrollView.alwaysBounceHorizontal = false
        webView.allowsBackForwardNavigationGestures = true
        webView.translatesAutoresizingMaskIntoConstraints = false

        var request = URLRequest(
            url: CompanionMapStyle.mapURL,
            cachePolicy: .useProtocolCachePolicy,
            timeoutInterval: 45
        )
        request.setValue("pl-PL,pl;q=0.9,en;q=0.7", forHTTPHeaderField: "Accept-Language")
        webView.load(request)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.onLoadingChanged = { loading in isLoading = loading }
        context.coordinator.onError = { message in errorMessage = message }

        guard context.coordinator.reloadToken != reloadToken else { return }
        context.coordinator.reloadToken = reloadToken
        webView.load(URLRequest(
            url: CompanionMapStyle.mapURL,
            cachePolicy: .reloadIgnoringLocalCacheData,
            timeoutInterval: 45
        ))
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var onLoadingChanged: (Bool) -> Void
        var onError: (String?) -> Void
        var reloadToken: Int

        init(
            onLoadingChanged: @escaping (Bool) -> Void,
            onError: @escaping (String?) -> Void,
            reloadToken: Int
        ) {
            self.onLoadingChanged = onLoadingChanged
            self.onError = onError
            self.reloadToken = reloadToken
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            onLoadingChanged(true)
            onError(nil)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            onLoadingChanged(false)
            onError(nil)
            webView.evaluateJavaScript("window.dispatchEvent(new Event('resize'))", completionHandler: nil)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            onLoadingChanged(false)
            onError(error.localizedDescription)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            onLoadingChanged(false)
            onError(error.localizedDescription)
        }
    }
}
