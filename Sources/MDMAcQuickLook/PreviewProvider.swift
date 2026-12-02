import Foundation
import JavaScriptCore
import QuickLookUI
import UniformTypeIdentifiers

/// Quick Look (space bar) preview for Markdown files. Returns a self-contained HTML page
/// rendered with the same parser and stylesheet as the MDMAc window.
@objc(PreviewProvider)
final class PreviewProvider: QLPreviewProvider, QLPreviewingController {
    func providePreview(for request: QLFilePreviewRequest) async throws -> QLPreviewReply {
        let html = try MarkdownPage.html(forFileAt: request.fileURL)
        return QLPreviewReply(dataOfContentType: .html, contentSize: CGSize(width: 860, height: 1000)) { _ in
            Data(html.utf8)
        }
    }
}

enum MarkdownPage {
    struct RenderError: Error {}

    static func html(forFileAt url: URL, resources: Bundle = .main) throws -> String {
        let source = String(decoding: try Data(contentsOf: url), as: UTF8.self)
        guard let markedURL = resources.url(forResource: "marked", withExtension: "js"),
              let cssURL = resources.url(forResource: "style", withExtension: "css"),
              let ctx = JSContext() else { throw RenderError() }
        ctx.evaluateScript(try String(contentsOf: markedURL, encoding: .utf8))

        let dir = url.deletingLastPathComponent()
        let inlineImage: @convention(block) (String) -> String? = { imageDataURI($0, relativeTo: dir) }
        ctx.setObject(inlineImage, forKeyedSubscript: "mdmacImage" as NSString)
        ctx.setObject(source, forKeyedSubscript: "mdmacSource" as NSString)
        // Quick Look has no base URL, so local images become data: URIs: Markdown images
        // and raw HTML ones (<img src>, <picture><source srcset>, as in many GitHub READMEs).
        let body = ctx.evaluateScript("""
            const local = (u) => !/^([a-z][a-z0-9+.-]*:|\\/\\/|#)/i.test(u);
            const inline = (u) => (local(u) && mdmacImage(u)) || u;
            const inlineSet = (v) => v.split(',').map((c) => c.trim().replace(/^\\S+/, inline)).join(', ');
            marked.parse(mdmacSource.replace(/^---\\r?\\n[\\s\\S]*?\\r?\\n---\\r?\\n/, ''), {
              gfm: true,
              walkTokens(t) {
                if (t.type === 'image') t.href = inline(t.href);
                if (t.type === 'html') t.text = t.text.replace(/(\\s(src|srcset)\\s*=\\s*)(["'])(.*?)\\3/gi,
                  (m, pre, attr, q, v) => pre + q + (attr.toLowerCase() === 'srcset' ? inlineSet(v) : inline(v)) + q);
              },
            })
            """)
        guard ctx.exception == nil, let body, body.isString else { throw RenderError() }

        // No scripts at all in the preview; images are inlined as data: URIs.
        return """
            <!doctype html><html><head><meta charset="utf-8"><meta name="color-scheme" content="light dark">
            <meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; img-src data: https: http:">
            <style>\(try String(contentsOf: cssURL, encoding: .utf8))</style>
            </head><body><article class="markdown-body">\(body.toString() ?? "")</article></body></html>
            """
    }

    /// Reads a relative/absolute local image and returns it as a data: URI (images only, max 20 MB).
    static func imageDataURI(_ href: String, relativeTo dir: URL) -> String? {
        let path = String(href.prefix { $0 != "?" && $0 != "#" })
        let url = URL(fileURLWithPath: path.removingPercentEncoding ?? path, relativeTo: dir).standardizedFileURL
        guard let type = UTType(filenameExtension: url.pathExtension), type.conforms(to: .image),
              let mime = type.preferredMIMEType,
              let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize, size <= 20_000_000,
              let data = try? Data(contentsOf: url) else { return nil }
        return "data:\(mime);base64,\(data.base64EncodedString())"
    }
}
