import SwiftUI
import WebKit

/// WebKit-based table renderer for CSV data
struct TableWebView: NSViewRepresentable {
    let document: CSVDocument?
    let zoomLevel: CGFloat
    let reloadToken: UUID

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.preferences.setValue(true, forKey: "developerExtrasEnabled")

        let contentController = configuration.userContentController
        contentController.add(context.coordinator, name: "csvViewer")

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.setValue(false, forKey: "drawsBackground")

        // Load the HTML template
        if let htmlURL = Bundle.module.url(forResource: "table", withExtension: "html") {
            webView.loadFileURL(htmlURL, allowingReadAccessTo: htmlURL.deletingLastPathComponent())
        }

        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        // Update coordinator's reference to current state
        context.coordinator.parent = self

        // Only execute JavaScript if page is loaded
        guard context.coordinator.isLoaded else { return }

        // Update zoom level
        let zoomScript = "setZoom(\(zoomLevel));"
        webView.evaluateJavaScript(zoomScript, completionHandler: nil)

        // Check if we need to reload data
        if context.coordinator.lastReloadToken != reloadToken {
            context.coordinator.lastReloadToken = reloadToken
            renderTable(webView: webView, document: document)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    private func renderTable(webView: WKWebView, document: CSVDocument?) {
        guard let document = document else {
            webView.evaluateJavaScript("showEmpty();", completionHandler: nil)
            return
        }

        let data = TableData(
            columns: document.columns.map { $0.name },
            rows: document.rows
        )

        do {
            let jsonData = try JSONEncoder().encode(data)
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                let script = "renderTable(\(jsonString));"
                webView.evaluateJavaScript(script) { _, error in
                    if let error = error {
                        print("Error rendering table: \(error)")
                    }
                }
            }
        } catch {
            print("Error encoding table data: \(error)")
        }
    }

    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        var parent: TableWebView
        var lastReloadToken: UUID?
        var isLoaded = false

        init(_ parent: TableWebView) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            isLoaded = true
            lastReloadToken = parent.reloadToken

            // Render table after page loads
            parent.renderTable(webView: webView, document: parent.document)

            // Apply initial zoom
            let zoomScript = "setZoom(\(parent.zoomLevel));"
            webView.evaluateJavaScript(zoomScript, completionHandler: nil)
        }

        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any],
                  let type = body["type"] as? String else {
                return
            }

            switch type {
            case "ready":
                // Web view is ready
                break
            case "scrollPosition":
                // Handle scroll position save if needed
                break
            default:
                break
            }
        }
    }
}

/// Data structure for JSON encoding
private struct TableData: Encodable {
    let columns: [String]
    let rows: [[String]]
}
