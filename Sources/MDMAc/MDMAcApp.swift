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
/// Markdown is rendered; YAML, dotenv and Dockerfile get a code view (the file name decides, in code.js).
struct MarkdownDocument: FileDocument {
    // `.data` lets in the files macOS gives no type of their own: Dockerfile, .env, .env.example…
    static var readableContentTypes: [UTType] { UTType.markdownTypes + [.plainText, .yaml, .data] }
    var text: String

    init(configuration: ReadConfiguration) throws {
        // A NUL byte near the start means a binary file, which `.data` would otherwise let through.
        guard let data = configuration.file.regularFileContents, !data.prefix(8192).contains(0) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        text = String(decoding: data, as: UTF8.self)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}

enum Theme: String, CaseIterable, Identifiable {
    case system, light, dark, dracula
    var id: Self { self }

    var title: String {
        switch self {
        case .system: "Automatic (follow macOS)"
        case .light: "Light"
        case .dark: "Dark"
        case .dracula: "Dracula"
        }
    }

    /// Dracula is a dark window whose document and sidebar take the Dracula palette (style.css).
    var appearance: NSAppearance? {
        switch self {
        case .system: nil
        case .light: NSAppearance(named: .aqua)
        case .dark, .dracula: NSAppearance(named: .darkAqua)
        }
    }

    static let draculaBackground = NSColor(srgbRed: 40 / 255, green: 42 / 255, blue: 54 / 255, alpha: 1)  // #282a36
    static let draculaSidebar = NSColor(srgbRed: 33 / 255, green: 34 / 255, blue: 44 / 255, alpha: 1)     // #21222c

    static var current: Theme {
        Theme(rawValue: UserDefaults.standard.string(forKey: "theme") ?? "") ?? .system
    }
}

/// Text size of the preview, shared by every window and kept between launches.
enum Zoom {
    static let key = "zoom"
    private static let steps: [Double] = [0.5, 0.67, 0.8, 0.9, 1, 1.1, 1.25, 1.5, 1.75, 2, 2.5, 3]

    static var current: Double { UserDefaults.standard.object(forKey: key) as? Double ?? 1 }
    static func set(_ value: Double) { UserDefaults.standard.set(value, forKey: key) }
    static func zoomIn() { set(steps.first { $0 > current + 0.001 } ?? steps.last!) }
    static func zoomOut() { set(steps.last { $0 < current - 0.001 } ?? steps.first!) }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        NSApp.appearance = Theme.current.appearance
        // Start on the welcome window, not on the open panel macOS shows to document apps.
        UserDefaults.standard.register(defaults: ["NSShowAppCentricOpenPanelInsteadOfUntitledFile": false])
        // ⌘= also zooms in, for keyboards where + needs Shift (the menu item is ⌘+).
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            guard event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command,
                  event.charactersIgnoringModifiers == "=" else { return event }
            Zoom.zoomIn()
            return nil
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Documents opened from Finder arrive just after launch: wait for them before deciding.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            if NSDocumentController.shared.documents.isEmpty { WelcomeWindow.shared.show() }
        }
    }

    func applicationShouldOpenUntitledFile(_ sender: NSApplication) -> Bool { false }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        if !hasVisibleWindows { WelcomeWindow.shared.show() }
        return false
    }
}

/// The document of the front window, for menu commands that act on it.
private struct DocumentModelKey: FocusedValueKey {
    typealias Value = DocumentModel
}

extension FocusedValues {
    var documentModel: DocumentModel? {
        get { self[DocumentModelKey.self] }
        set { self[DocumentModelKey.self] = newValue }
    }
}

struct AppCommands: Commands {
    @FocusedValue(\.documentModel) private var document

    var body: some Commands {
        CommandGroup(after: .pasteboard) {
            Divider()
            Button("Find…") { document?.showFind() }.keyboardShortcut("f")
                .disabled(document == nil)
            Button("Find Next") { document?.find(backwards: false) }.keyboardShortcut("g")
                .disabled(document == nil)
            Button("Find Previous") { document?.find(backwards: true) }.keyboardShortcut("g", modifiers: [.command, .shift])
                .disabled(document == nil)
        }
        CommandGroup(before: .toolbar) {
            Button("Actual Size") { Zoom.set(1) }.keyboardShortcut("0")
            Button("Zoom In") { Zoom.zoomIn() }.keyboardShortcut("+")
            Button("Zoom Out") { Zoom.zoomOut() }.keyboardShortcut("-")
            Divider()
        }
        CommandGroup(before: .windowList) {
            Button("Welcome to MDMAc") { WelcomeWindow.shared.show() }
                .keyboardShortcut("1", modifiers: [.command, .shift])
            Divider()
        }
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
        .commands { AppCommands() }
        Settings {
            SettingsView().environmentObject(editors)
        }
    }
}
