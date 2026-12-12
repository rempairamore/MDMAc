import SwiftUI
import UniformTypeIdentifiers

/// Files opened in MDMAc, newest first, with the date they were last opened.
final class RecentFiles: ObservableObject {
    struct Item: Codable, Hashable {
        var path: String
        var opened: Date
    }

    static let shared = RecentFiles()
    private static let key = "recentFiles"
    private static let limit = 20

    @Published private(set) var items: [Item] {
        didSet { UserDefaults.standard.set(try? JSONEncoder().encode(items), forKey: Self.key) }
    }

    private init() {
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode([Item].self, from: data) {
            items = saved
        } else {
            // First run: start from macOS's own recent list (File › Open Recent), which has no dates.
            items = NSDocumentController.shared.recentDocumentURLs.map { Item(path: $0.path, opened: .distantPast) }
        }
    }

    func add(_ url: URL) {
        var list = items.filter { $0.path != url.path }
        list.insert(Item(path: url.path, opened: Date()), at: 0)
        items = Array(list.prefix(Self.limit))
    }

    func remove(_ item: Item) { items.removeAll { $0 == item } }
    func clear() { items = [] }

    /// Files that still exist, grouped as "Today", "Previous 7 days" and "Earlier".
    var groups: [(title: String, items: [Item])] {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? .distantPast
        let existing = items.filter { FileManager.default.fileExists(atPath: $0.path) }
        return [
            ("Today", existing.filter { calendar.isDateInToday($0.opened) }),
            ("Previous 7 days", existing.filter { !calendar.isDateInToday($0.opened) && $0.opened >= weekAgo }),
            ("Earlier", existing.filter { $0.opened < weekAgo }),
        ].filter { !$0.items.isEmpty }
    }
}

/// The window shown when MDMAc starts without a document, instead of the open panel.
@MainActor
final class WelcomeWindow {
    static let shared = WelcomeWindow()
    private var window: NSWindow?

    func show() {
        if window == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 680, height: 420),
                             styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
                             backing: .buffered, defer: false)
            w.title = "Welcome to MDMAc"
            w.titleVisibility = .hidden
            w.titlebarAppearsTransparent = true
            w.isMovableByWindowBackground = true
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView: WelcomeView())
            w.center()
            window = w
        }
        window?.makeKeyAndOrderFront(nil)
    }

    func close() { window?.close() }
}

enum DocumentOpener {
    static func open(_ url: URL) {
        NSDocumentController.shared.openDocument(withContentsOf: url, display: true) { _, _, error in
            if let error { NSAlert(error: error).runModal() }
        }
    }

    /// Any regular file may be dropped: Dockerfile and .env have no type to check, and
    /// opening a file that isn't text fails with an alert.
    static func isReadable(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true
    }
}

private struct WelcomeView: View {
    @ObservedObject private var recents = RecentFiles.shared
    @State private var dropTargeted = false

    var body: some View {
        HStack(spacing: 0) {
            recentList
                .frame(width: 230)
            Divider()
            openArea
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: 680, height: 420)
        .onDrop(of: [.fileURL], isTargeted: $dropTargeted) { providers in
            for provider in providers {
                _ = provider.loadObject(ofClass: URL.self) { url, _ in
                    guard let url, DocumentOpener.isReadable(url) else { return }
                    DispatchQueue.main.async { DocumentOpener.open(url) }
                }
            }
            return true
        }
    }

    private var recentList: some View {
        List {
            ForEach(recents.groups, id: \.title) { group in
                Section(group.title) {
                    ForEach(group.items, id: \.self) { item in
                        RecentRow(item: item)
                            .contentShape(Rectangle())
                            .onTapGesture { DocumentOpener.open(URL(fileURLWithPath: item.path)) }
                            .contextMenu {
                                Button("Show in Finder") {
                                    NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: item.path)])
                                }
                                Button("Remove from Recents") { recents.remove(item) }
                                Divider()
                                Button("Clear Recents") { recents.clear() }
                            }
                    }
                }
            }
        }
        .listStyle(.sidebar)
        .overlay {
            if recents.groups.isEmpty {
                Text("No recent files").foregroundStyle(.secondary)
            }
        }
    }

    private var openArea: some View {
        VStack(spacing: 18) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 96, height: 96)
            Button {
                NSDocumentController.shared.openDocument(nil)
            } label: {
                Label("Open .md file", systemImage: "doc.text")
                    .font(.title3.weight(.medium))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color(red: 0.325, green: 0.290, blue: 0.718))
            .controlSize(.large)
            HStack(spacing: 6) {
                Text("⌘O")
                    .font(.caption.monospaced())
                    .padding(.horizontal, 5)
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(.tertiary))
                Text("or drop a file here")
            }
            .font(.callout)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay {
            if dropTargeted {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(Color.accentColor, style: StrokeStyle(lineWidth: 2, dash: [8, 5]))
                    .padding(16)
            }
        }
    }
}

private struct RecentRow: View {
    let item: RecentFiles.Item

    var body: some View {
        let url = URL(fileURLWithPath: item.path)
        HStack(spacing: 8) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: item.path))
                .resizable()
                .frame(width: 20, height: 20)
            VStack(alignment: .leading, spacing: 1) {
                Text(url.lastPathComponent).lineLimit(1)
                Text((url.deletingLastPathComponent().path as NSString).abbreviatingWithTildeInPath)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
        }
        .help(item.path)
    }
}
