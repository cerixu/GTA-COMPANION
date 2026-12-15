import SwiftUI
import WebKit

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
        VStack(spacing: 0) {
            mapHeader
            ZStack {
                CompanionMapStyle.background
                CompanionMapWebView(
                    isLoading: $isLoading,
                    errorMessage: $errorMessage,
                    reloadToken: $reloadToken
                )
                .ignoresSafeArea(edges: .bottom)

                if let errorMessage {
                    VStack(spacing: 12) {
                        Image(systemName: "map")
                            .font(.system(size: 30, weight: .light))
                            .foregroundStyle(CompanionMapStyle.accent)
                        Text("Nie udało się otworzyć mapy")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text(errorMessage)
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
                } else if isLoading {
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
            }
        }
        .background(CompanionMapStyle.background)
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
        .padding(.vertical, 8)
        .background(CompanionMapStyle.background)
        .overlay(alignment: .bottom) {
            Rectangle().fill(.white.opacity(0.07)).frame(height: 0.5)
        }
    }
}

private struct CompanionMapWebView: UIViewRepresentable {
    @Binding var isLoading: Bool
    @Binding var errorMessage: String?
    @Binding var reloadToken: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(
            onLoadingChanged: { loading in
                isLoading = loading
            },
            onError: { message in
                errorMessage = message
            },
            reloadToken: reloadToken
        )
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.backgroundColor = UIColor(red: 0.035, green: 0.045, blue: 0.075, alpha: 1)
        webView.isOpaque = false
        webView.scrollView.backgroundColor = webView.backgroundColor
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.keyboardDismissMode = .onDrag
        webView.allowsBackForwardNavigationGestures = true

        var request = URLRequest(url: CompanionMapStyle.mapURL, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 45)
        request.setValue("pl-PL,pl;q=0.9,en;q=0.7", forHTTPHeaderField: "Accept-Language")
        webView.load(request)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.onLoadingChanged = { loading in
            isLoading = loading
        }
        context.coordinator.onError = { message in
            errorMessage = message
        }

        guard context.coordinator.reloadToken != reloadToken else { return }
        context.coordinator.reloadToken = reloadToken
        webView.load(URLRequest(url: CompanionMapStyle.mapURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 45))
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
