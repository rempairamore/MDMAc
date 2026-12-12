import AppKit
import UniformTypeIdentifiers
import WebKit

struct Heading: Identifiable, Hashable {
    let id: Int
    let level: Int
    let text: String
}

/// Owns the web view that renders one document, the table of contents and the file watcher.
final class DocumentModel: NSObject, ObservableObject, WKNavigationDelegate {
    @Published private(set) var headings: [Heading] = []
    @Published var activeHeading: Int?

    let webView: WKWebView
    private let templateURL = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "web")
    private var text = ""
    private var fileURL: URL?
    private var ready = false
    private var watcher: FileWatcher?

    override init() {
        let config = WKWebViewConfiguration()
        let content = config.userContentController
        // Scripts are injected natively, so the page CSP can forbid every script from the markdown.
        for name in ["marked", "code", "render"] {
            if let url = Bundle.main.url(forResource: name, withExtension: "js", subdirectory: "web"),
               let source = try? String(contentsOf: url, encoding: .utf8) {
                content.addUserScript(WKUserScript(source: source, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
            }
        }
        webView = WKWebView(frame: .zero, configuration: config)
        super.init()
        content.add(WeakMessageHandler(self), name: "mdmac")
        webView.navigationDelegate = self
        if let templateURL {
            webView.loadFileURL(templateURL, allowingReadAccessTo: URL(fileURLWithPath: "/"))
        }
    }

    deinit {
        webView.configuration.userContentController.removeScriptMessageHandler(forName: "mdmac")
    }

    func load(text: String, fileURL: URL?) {
        self.text = text
        self.fileURL = fileURL
        render(keepScroll: false)
        guard let fileURL else { return }
        watcher = FileWatcher(url: fileURL) { [weak self] in
            guard UserDefaults.standard.object(forKey: "autoReload") as? Bool ?? true,
                  let self, let data = try? Data(contentsOf: fileURL) else { return }
            let newText = String(decoding: data, as: UTF8.self)
            guard newText != self.text else { return }
            self.text = newText
            self.render(keepScroll: true)
        }
    }

    /// Tells the page which theme is picked, and tints the title bar to match Dracula.
    func applyTheme() {
        let theme = Theme.current
        webView.evaluateJavaScript("MDMAc.setTheme('\(theme.rawValue)')")
        webView.window?.titlebarAppearsTransparent = theme == .dracula
        webView.window?.backgroundColor = theme == .dracula ? Theme.draculaBackground : .windowBackgroundColor
    }

    // MARK: - Find

    @Published var findVisible = false
    @Published var findQuery = "" {
        didSet { if findVisible, findQuery != oldValue { startFind() } }  // search as the query is typed
    }
    @Published private(set) var findStatus = ""  // "3 of 12", "Not found" or nothing
    @Published private(set) var findFocus = 0    // changes when the find field should take the cursor
    private var findTotal = 0

    /// Opens the find bar, or puts the cursor back in it. A query left from before is searched again.
    func showFind() {
        findVisible = true
        findFocus += 1
        if !findQuery.isEmpty { startFind() }
    }

    func hideFind() {
        findVisible = false
        webView.evaluateJavaScript("MDMAc.endFind()")
        webView.window?.makeFirstResponder(webView)
    }

    /// A new search (the query or the document changed): marks every match.
    func startFind(scroll: Bool = true) {
        let query = findQuery
        guard let json = try? JSONEncoder().encode(query), let literal = String(data: json, encoding: .utf8) else { return }
        webView.evaluateJavaScript("MDMAc.find(\(literal), \(scroll))") { [weak self] result, _ in
            guard let self, query == self.findQuery, let found = result as? [Int], found.count == 2 else { return }
            self.findTotal = found[0]
            self.showPosition(found[1])
        }
    }

    /// Moves to the next or the previous match, wrapping around.
    func find(backwards: Bool) {
        guard findVisible else { return showFind() }
        webView.evaluateJavaScript("MDMAc.findStep(\(backwards ? -1 : 1))") { [weak self] position, _ in
            self?.showPosition(position as? Int ?? 0)
        }
    }

    private func showPosition(_ position: Int) {
        findStatus = findQuery.isEmpty ? "" : findTotal == 0 ? "Not found" : "\(position) of \(findTotal)"
    }

    func scrollTo(heading index: Int) {
        webView.evaluateJavaScript("MDMAc.scrollToHeading(\(index))")
    }

    private func render(keepScroll: Bool) {
        guard ready else { return }
        let payload: [String: String] = [
            "md": text,
            "name": fileURL?.lastPathComponent ?? "",  // picks Markdown or a code view (code.js)
            "base": fileURL?.deletingLastPathComponent().absoluteString ?? "",
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: payload),
              let json = String(data: data, encoding: .utf8) else { return }
        webView.evaluateJavaScript("MDMAc.render(\(json), \(keepScroll))")
        if findVisible { startFind(scroll: false) }  // the new page has no marks yet
    }

    // MARK: - Messages from render.js

    fileprivate func receive(_ body: Any) {
        guard let msg = body as? [String: Any], let type = msg["type"] as? String else { return }
        switch type {
        case "toc":
            let items = msg["items"] as? [[String: Any]] ?? []
            headings = items.enumerated().map { i, item in
                Heading(id: i, level: item["level"] as? Int ?? 1, text: item["text"] as? String ?? "")
            }
        case "active":
            let index = msg["index"] as? Int
            if activeHeading != index { activeHeading = index }
        case "open":
            if let string = msg["url"] as? String, let url = URL(string: string) { openLink(url) }
        default:
            break
        }
    }

    private func openLink(_ url: URL) {
        switch url.scheme?.lowercased() {
        case "http", "https", "mailto":
            NSWorkspace.shared.open(url)
        case "file":
            var clean = URLComponents(url: url, resolvingAgainstBaseURL: false)
            clean?.fragment = nil
            guard let target = clean?.url else { return }
            if let type = UTType(filenameExtension: target.pathExtension),
               UTType.markdownTypes.contains(where: type.conforms(to:)) {
                NSDocumentController.shared.openDocument(withContentsOf: target, display: true) { _, _, _ in }
            } else {
                // Never launch local files from a document link: show them in Finder instead.
                NSWorkspace.shared.activateFileViewerSelecting([target])
            }
        default:
            break
        }
    }

    // MARK: - WKNavigationDelegate

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        // Only the bundled template may load; links are handled by render.js -> openLink.
        decisionHandler(action.request.url == templateURL && !ready ? .allow : .cancel)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        ready = true
        applyTheme()
        render(keepScroll: false)
    }
}

/// Breaks the retain cycle WKUserContentController -> handler -> web view.
private final class WeakMessageHandler: NSObject, WKScriptMessageHandler {
    weak var model: DocumentModel?
    init(_ model: DocumentModel) { self.model = model }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        model?.receive(message.body)
    }
}
