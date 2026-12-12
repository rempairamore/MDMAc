import SwiftUI
import WebKit

struct DocumentView: View {
    let initialText: String
    let fileURL: URL?

    @EnvironmentObject private var store: EditorStore
    @StateObject private var model = DocumentModel()
    @AppStorage(Zoom.key) private var zoom = 1.0
    @AppStorage("theme") private var theme = Theme.system

    var body: some View {
        NavigationSplitView {
            TableOfContents(model: model)
                .scrollContentBackground(theme == .dracula ? .hidden : .automatic)
                .background(theme == .dracula ? AnyShapeStyle(Color(nsColor: Theme.draculaSidebar)) : AnyShapeStyle(.clear))
                .navigationSplitViewColumnWidth(min: 160, ideal: 210, max: 320)
        } detail: {
            VStack(spacing: 0) {
                if model.findVisible {
                    FindBar(model: model)
                    Divider()
                }
                WebViewHost(webView: model.webView)
            }
            .frame(minWidth: 420, minHeight: 300)
        }
        .focusedSceneValue(\.documentModel, model)  // for the Find commands of the Edit menu
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { model.showFind() } label: { Label("Find", systemImage: "text.magnifyingglass") }
                    .labelStyle(.titleAndIcon)
                    .help("Find in the document (⌘F)")
            }
            ToolbarItem(placement: .primaryAction) {
                ControlGroup {
                    Button(action: Zoom.zoomOut) { Label("Zoom Out", systemImage: "minus.magnifyingglass") }
                        .help("Zoom out (⌘-)")
                    Button(action: Zoom.zoomIn) { Label("Zoom In", systemImage: "plus.magnifyingglass") }
                        .help("Zoom in (⌘+)")
                }
            }
            // One toolbar item per editor, identified by its whole value: AppKit doesn't resize
            // an existing toolbar item when its content changes, so a changed editor gets a new item.
            ToolbarItemGroup(placement: .primaryAction) {
                ForEach(store.installed, id: \.self) { editor in
                    Button {
                        if let fileURL { store.open(fileURL, with: editor) }
                    } label: {
                        Label { Text(editor.label) } icon: { Image(nsImage: store.icon(editor)) }
                    }
                    .labelStyle(.titleAndIcon)
                    .help("Open in \(editor.label)")
                }
            }
        }
        .onChange(of: zoom) { model.webView.pageZoom = $0 }
        .onChange(of: theme) { _ in model.applyTheme() }
        .onAppear {
            model.webView.pageZoom = zoom
            model.load(text: initialText, fileURL: fileURL)
            DispatchQueue.main.async { model.applyTheme() }  // once the web view is in its window
            if let fileURL { RecentFiles.shared.add(fileURL) }
            WelcomeWindow.shared.close()
        }
    }
}

/// The bar above the document: type to search, Return or the arrows for the next match, Esc to close.
private struct FindBar: View {
    @ObservedObject var model: DocumentModel
    @AppStorage("theme") private var theme = Theme.system
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField("Find in document", text: $model.findQuery)
                .textFieldStyle(.plain)
                .focused($focused)
                .onSubmit { model.find(backwards: false) }
            Text(model.findStatus).font(.callout).foregroundStyle(.secondary)
            Button { model.find(backwards: true) } label: { Image(systemName: "chevron.up") }
                .help("Previous match (⇧⌘G)")
            Button { model.find(backwards: false) } label: { Image(systemName: "chevron.down") }
                .help("Next match (⌘G)")
            Button("Done") { model.hideFind() }
                .keyboardShortcut(.cancelAction)
        }
        .controlSize(.small)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        // Only behind the bar itself: by default a background also fills the title bar above it.
        .background(theme == .dracula ? AnyShapeStyle(Color(nsColor: Theme.draculaSidebar)) : AnyShapeStyle(.bar),
                    ignoresSafeAreaEdges: [])
        .onChange(of: model.findFocus) { _ in focused = true }
        .onAppear { focused = true }
    }
}

private struct TableOfContents: View {
    @ObservedObject var model: DocumentModel

    var body: some View {
        // The setter only runs on user clicks; scroll-spy updates go straight to the model.
        let selection = Binding<Int?>(
            get: { model.activeHeading },
            set: { if let i = $0 { model.scrollTo(heading: i) } })

        List(selection: selection) {
            Section("Contents") {
                ForEach(model.headings) { heading in
                    Text(heading.text)
                        .lineLimit(1)
                        .fontWeight(heading.level == 1 ? .semibold : .regular)
                        .padding(.leading, CGFloat(max(0, heading.level - 1)) * 12)
                        .tag(heading.id)
                }
            }
        }
        .overlay {
            if model.headings.isEmpty {
                Text("No headings").foregroundStyle(.secondary)
            }
        }
    }
}

private struct WebViewHost: NSViewRepresentable {
    let webView: WKWebView
    func makeNSView(context: Context) -> WKWebView { webView }
    func updateNSView(_ nsView: WKWebView, context: Context) {}
}
