import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject private var store: EditorStore
    @AppStorage("theme") private var theme = Theme.system
    @AppStorage("autoReload") private var autoReload = true
    @State private var message: String?

    var body: some View {
        Form {
            Section {
                ForEach($store.editors) { $editor in
                    EditorRow(editor: $editor)
                }
                HStack {
                    Button("Add editor…", action: addEditor)
                        .disabled(store.editors.count >= EditorStore.maxCount)
                    Spacer()
                    Button("Restore defaults") { store.restoreDefaults() }
                }
            } header: {
                Text("Editor buttons (max \(EditorStore.maxCount))")
            } footer: {
                Text("Shown at the top of every window, in this order. You can pick any app from the Applications folder.")
                    .font(.caption).foregroundStyle(.secondary)
            }

            Section("General") {
                Picker("Theme", selection: $theme) {
                    ForEach(Theme.allCases) { Text($0.title).tag($0) }
                }
                .onChange(of: theme) { NSApp.appearance = $0.appearance }
                Toggle("Reload when the file changes", isOn: $autoReload)
                LabeledContent("Default app for Markdown files") {
                    Button("Make MDMAc the default", action: makeDefault)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 500)
        .fixedSize(horizontal: false, vertical: true)
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {}
    }

    private func addEditor() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.applicationBundle]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.prompt = "Add"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        message = store.add(appAt: url)
    }

    private func makeDefault() {
        Task {
            do {
                for type in [UTType.markdown, .mdmacMarkdown] {
                    try await NSWorkspace.shared.setDefaultApplication(at: Bundle.main.bundleURL, toOpen: type)
                }
                message = "MDMAc now opens Markdown files."
            } catch {
                message = "Couldn't change the default app: \(error.localizedDescription)"
            }
        }
    }
}

private struct EditorRow: View {
    @Binding var editor: Editor
    @EnvironmentObject private var store: EditorStore

    var body: some View {
        let index = store.editors.firstIndex(of: editor) ?? 0
        HStack(spacing: 10) {
            Image(nsImage: store.icon(editor, size: 24))
            VStack(alignment: .leading, spacing: 2) {
                TextField("Label", text: $editor.label, prompt: Text("Button label"))
                    .labelsHidden()
                    .textFieldStyle(.plain)
                    .help("Text shown on the toolbar button")
                Text(store.appURL(editor)?.deletingPathExtension().lastPathComponent ?? "Not installed: its button is hidden")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Group {
                Button { move(index, by: -1) } label: { Image(systemName: "chevron.up") }
                    .disabled(index == 0).help("Move up (further left in the toolbar)")
                Button { move(index, by: 1) } label: { Image(systemName: "chevron.down") }
                    .disabled(index == store.editors.count - 1).help("Move down (further right in the toolbar)")
                Button { store.editors.remove(at: index) } label: { Image(systemName: "minus.circle") }
                    .help("Remove")
            }
            .buttonStyle(.borderless)
        }
    }

    private func move(_ index: Int, by offset: Int) {
        store.editors.swapAt(index, index + offset)
    }
}
