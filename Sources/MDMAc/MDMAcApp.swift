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

struct AppCommands: Commands {
    var body: some Commands {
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
