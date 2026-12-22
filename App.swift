import SwiftUI
import WebKit

@main
struct NoReelsApp: App {
    var body: some Scene {
        WindowGroup { Web().ignoresSafeArea(.keyboard) }
    }
}

struct Web: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let js = """
        (function () {
          const s = document.createElement('style');
          s.textContent = 'a[href="/reels/"], a[href^="/reels/?"] { display: none !important; }';
          document.documentElement.appendChild(s);
          // Instagram changes pages without reloading, so keep checking
          setInterval(function () {
            if (location.pathname.startsWith('/reels')) location.replace('/');
          }, 300);
        })();
        """
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.userContentController.addUserScript(
            WKUserScript(source: js, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        let web = WKWebView(frame: .zero, configuration: config)
        web.allowsBackForwardNavigationGestures = true
        web.load(URLRequest(url: URL(string: "https://www.instagram.com/")!))
        return web
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
