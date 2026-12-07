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

            FitsWebsiteView()
        }
        .background(Color(red: 0.035, green: 0.045, blue: 0.075))
    }
}

private struct FitsWebsiteView: UIViewRepresentable {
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
        webView.load(URLRequest(url: URL(string: "https://gtafits.com")!,
                                cachePolicy: .returnCacheDataElseLoad,
                                timeoutInterval: 30))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}
}
