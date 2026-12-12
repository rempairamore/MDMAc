import Foundation
import JavaScriptCore
import QuickLookUI
import UniformTypeIdentifiers

/// Quick Look (space bar) preview for Markdown and for the code views of code.js (YAML, TOML,
/// dotenv, Dockerfile, ignore files). Returns a
/// self-contained HTML page made with the same code and stylesheet as the MDMAc window.
///
/// Dockerfile and .env have no type of their own on macOS, so the extension is registered for
/// `public.data`: Quick Look also asks it about every file of unknown type. For those it throws,
/// and Quick Look shows its standard preview.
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
    struct UnsupportedFile: Error {}

    static func html(forFileAt url: URL, resources: Bundle = .main) throws -> String {
        guard let markedURL = resources.url(forResource: "marked", withExtension: "js"),
              let codeURL = resources.url(forResource: "code", withExtension: "js"),
              let cssURL = resources.url(forResource: "style", withExtension: "css"),
              let ctx = JSContext() else { throw RenderError() }
        ctx.evaluateScript(try String(contentsOf: markedURL, encoding: .utf8))
        ctx.evaluateScript(try String(contentsOf: codeURL, encoding: .utf8))

        // The file name picks the view (code.js). A name it doesn't know is Markdown only when the
        // file has a text type: anything else came in through `public.data` and isn't ours to show.
        let name = url.lastPathComponent
        let kindValue = ctx.objectForKeyedSubscript("MDMAcCode")?.invokeMethod("kind", withArguments: [name])
        let kind = kindValue?.isString == true ? kindValue?.toString() : nil
        if kind == nil {
            let type = try? url.resourceValues(forKeys: [.contentTypeKey]).contentType
            guard type?.conforms(to: .text) == true else { throw UnsupportedFile() }
        }
        let data = try Data(contentsOf: url)
        guard !data.prefix(8192).contains(0) else { throw UnsupportedFile() } // binary, whatever its name
        ctx.setObject(String(decoding: data, as: UTF8.self), forKeyedSubscript: "mdmacSource" as NSString)
        ctx.setObject(name, forKeyedSubscript: "mdmacName" as NSString)
        let css = try String(contentsOf: cssURL, encoding: .utf8)

        if let kind, kind != "markdown" {
            ctx.setObject(kind, forKeyedSubscript: "mdmacKind" as NSString)
            let body = ctx.evaluateScript("MDMAcCode.html(mdmacSource, mdmacKind)")
            guard ctx.exception == nil, let body, body.isString else { throw RenderError() }
            return page(css: css, articleClass: "markdown-body code", body: body.toString() ?? "")
        }

        let dir = url.deletingLastPathComponent()
        let inlineImage: @convention(block) (String) -> String? = { imageDataURI($0, relativeTo: dir) }
        ctx.setObject(inlineImage, forKeyedSubscript: "mdmacImage" as NSString)
        // Quick Look has no base URL, so local images become data: URIs: Markdown images
        // and raw HTML ones (<img src>, <picture><source srcset>, as in many GitHub READMEs).
        let body = ctx.evaluateScript("""
            const local = (u) => !/^([a-z][a-z0-9+.-]*:|\\/\\/|#)/i.test(u);
            const inline = (u) => (local(u) && mdmacImage(u)) || u;
            const inlineSet = (v) => v.split(',').map((c) => c.trim().replace(/^\\S+/, inline)).join(', ');
            const md = MDMAcCode.markdown(mdmacSource, mdmacName); // no front matter, no MDX imports
            marked.parse(md.source, {
              gfm: true,
              breaks: md.breaks,
              walkTokens(t) {
                if (t.type === 'image') t.href = inline(t.href);
                if (t.type === 'html') t.text = t.text.replace(/(\\s(src|srcset)\\s*=\\s*)(["'])(.*?)\\3/gi,
                  (m, pre, attr, q, v) => pre + q + (attr.toLowerCase() === 'srcset' ? inlineSet(v) : inline(v)) + q);
              },
            })
            """)
        guard ctx.exception == nil, let body, body.isString else { throw RenderError() }
        return page(css: css, articleClass: "markdown-body", body: body.toString() ?? "")
    }

    /// True when Dracula is the theme picked in MDMAc's Settings. The extension is sandboxed and
    /// has its own preferences, so it reads the app's preferences file (it may read files).
    static var usesDracula: Bool {
        guard let home = getpwuid(getuid())?.pointee.pw_dir else { return false }
        let prefs = NSDictionary(contentsOfFile: String(cString: home) + "/Library/Preferences/app.mdmac.MDMAc.plist")
        return prefs?["theme"] as? String == "dracula"
    }

    /// No scripts at all in the preview; images are inlined as data: URIs.
    /// Light and dark follow macOS; Dracula replaces both when it is the app's theme.
    private static func page(css: String, articleClass: String, body: String) -> String {
        """
        <!doctype html><html\(usesDracula ? " data-theme=\"dracula\"" : "")><head><meta charset="utf-8"><meta name="color-scheme" content="light dark">
        <meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; img-src data: https: http:">
        <style>\(css)</style>
        </head><body><article class="\(articleClass)">\(body)</article></body></html>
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
