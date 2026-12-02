import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static let markdown = UTType(importedAs: "net.daringfireball.markdown")
    /// .mkd, .mkdn, .rmd, .qmd… (see UTExportedTypeDeclarations in Info.plist); a kind of `markdown`.
    static let mdmacMarkdown = UTType(exportedAs: "app.mdmac.markdown", conformingTo: .markdown)

    /// Every type MDMAc treats as Markdown, including those declared by other apps (iA Writer, Quarto…).
    static let markdownTypes: [UTType] = [.markdown, .mdmacMarkdown]
        + ["public.markdown", "net.ia.markdown", "com.unknown.md", "org.quarto.qmarkdown"].compactMap(UTType.init)
}

/// Read-only document: MDMAc never writes files, it only shows them.
struct MarkdownDocument: FileDocument {
    static var readableContentTypes: [UTType] { UTType.markdownTypes + [.plainText] }
    var text: String

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        text = String(decoding: data, as: UTF8.self)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}

enum Theme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: Self { self }

    var title: String {
        switch self {
        case .system: "Automatic (follow macOS)"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var appearance: NSAppearance? {
        switch self {
        case .system: nil
        case .light: NSAppearance(named: .aqua)
        case .dark: NSAppearance(named: .darkAqua)
        }
    }

    static var current: Theme {
        Theme(rawValue: UserDefaults.standard.string(forKey: "theme") ?? "") ?? .system
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApp.appearance = Theme.current.appearance
    }
}

@main
struct MDMAcApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var editors = EditorStore()

    var body: some Scene {
        DocumentGroup(viewing: MarkdownDocument.self) { file in
            DocumentView(initialText: file.document.text, fileURL: file.fileURL)
                .environmentObject(editors)
        }
        Settings {
            SettingsView().environmentObject(editors)
        }
    }
}
