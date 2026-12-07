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

            GTAWebMap()
                .background(Color(red: 0.035, green: 0.045, blue: 0.075))
        }
    }
}

private struct GTAWebMap: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.035, green: 0.045, blue: 0.075, alpha: 1)
        webView.scrollView.backgroundColor = webView.backgroundColor
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.allowsBackForwardNavigationGestures = true
        webView.load(URLRequest(url: URL(string: "https://gtatown.com/map")!,
                                cachePolicy: .returnCacheDataElseLoad,
                                timeoutInterval: 30))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}
}
