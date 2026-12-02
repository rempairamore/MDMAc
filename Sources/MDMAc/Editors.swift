import AppKit
import UniformTypeIdentifiers

struct Editor: Codable, Identifiable, Hashable {
    var id = UUID()
    var bundleID: String
    var label: String
}

/// The (max 3) editors shown in the toolbar, persisted in UserDefaults.
final class EditorStore: ObservableObject {
    static let maxCount = 3
    static let defaults = [
        Editor(bundleID: "com.microsoft.VSCode", label: "VS Code"),
        Editor(bundleID: "com.apple.TextEdit", label: "TextEdit"),
        Editor(bundleID: "com.coteditor.CotEditor", label: "CotEditor"),
    ]
    private static let key = "editors"

    @Published var editors: [Editor] {
        didSet { UserDefaults.standard.set(try? JSONEncoder().encode(editors), forKey: Self.key) }
    }

    init() {
        let saved = UserDefaults.standard.data(forKey: Self.key)
            .flatMap { try? JSONDecoder().decode([Editor].self, from: $0) }
        editors = saved ?? Self.defaults
    }

    func appURL(_ editor: Editor) -> URL? {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: editor.bundleID)
    }

    func icon(_ editor: Editor, size: CGFloat = 16) -> NSImage {
        let image = appURL(editor).map { NSWorkspace.shared.icon(forFile: $0.path) }
            ?? NSWorkspace.shared.icon(for: .application)
        image.size = NSSize(width: size, height: size)
        return image
    }

    /// Adds the app chosen by the user. Returns an error message, or nil on success.
    func add(appAt url: URL) -> String? {
        guard editors.count < Self.maxCount else { return "You can have at most \(Self.maxCount) editors." }
        guard let bundleID = Bundle(url: url)?.bundleIdentifier else { return "\(url.lastPathComponent) isn't a valid app." }
        guard !editors.contains(where: { $0.bundleID == bundleID }) else { return "This editor is already in the list." }
        let name = FileManager.default.displayName(atPath: url.path)
        editors.append(Editor(bundleID: bundleID, label: (name as NSString).deletingPathExtension))
        return nil
    }

    func open(_ file: URL, with editor: Editor) {
        guard let app = appURL(editor) else {
            alert("\(editor.label) isn't installed on this Mac.",
                  "Choose another editor in MDMAc › Settings.")
            return
        }
        NSWorkspace.shared.open([file], withApplicationAt: app, configuration: .init()) { _, error in
            guard let error else { return }
            DispatchQueue.main.async {
                self.alert("Couldn't open the file in \(editor.label).", error.localizedDescription)
            }
        }
    }

    private func alert(_ title: String, _ text: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = text
        alert.runModal()
    }
}
