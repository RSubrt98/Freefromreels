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
          const css = document.createElement('style');
          css.textContent = '* { -webkit-user-select: none !important; -webkit-touch-callout: none !important; } input, textarea, [contenteditable="true"] { -webkit-user-select: text !important; }';
          document.documentElement.appendChild(css);
          const nags = ['open app', 'open instagram', 'use the app', 'get the app', 'otevřít aplikaci', 'otevřít instagram', 'použít aplikaci'];
          setInterval(function () {
            let v = document.querySelector('meta[name="viewport"]');
            const want = 'width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover';
            if (v && v.content !== want) v.content = want;
            document.querySelectorAll('a, button, [role="button"]').forEach(function (e) {
              if (nags.includes((e.textContent || '').trim().toLowerCase())) e.style.display = 'none';
            });
          }, 500);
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
        web.allowsLinkPreview = false
        web.navigationDelegate = context.coordinator
        let refresh = UIRefreshControl()
        refresh.addTarget(context.coordinator, action: #selector(Coordinator.reload(_:)), for: .valueChanged)
        web.scrollView.refreshControl = refresh
        context.coordinator.web = web
        web.load(URLRequest(url: URL(string: "https://www.instagram.com/")!))
        return web
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, WKNavigationDelegate {
        weak var web: WKWebView?

        @objc func reload(_ control: UIRefreshControl) {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            web?.reload()
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            webView.scrollView.refreshControl?.endRefreshing()
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            webView.scrollView.refreshControl?.endRefreshing()
        }

        // Stop Instagram bouncing you to the real app or the App Store
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            let url = action.request.url
            let leaves = url?.scheme == "instagram" || url?.scheme == "itms-appss" || url?.host == "apps.apple.com"
            decisionHandler(leaves ? .cancel : .allow)
        }
    }
}
