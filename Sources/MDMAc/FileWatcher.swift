import Foundation

/// Calls `onChange` on the main queue whenever the file is written.
/// Editors often save by replacing the file, so after a rename/delete it re-attaches to the new file.
final class FileWatcher {
    private let url: URL
    private let onChange: () -> Void
    private var source: DispatchSourceFileSystemObject?

    init(url: URL, onChange: @escaping () -> Void) {
        self.url = url
        self.onChange = onChange
        start(retries: 0, notify: false)
    }

    deinit { source?.cancel() }

    private func start(retries: Int, notify: Bool) {
        let fd = open(url.path, O_EVTONLY)
        guard fd >= 0 else {
            // The file may be mid-replace; give up after ~2 s (it was really deleted).
            if retries < 10 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in self?.start(retries: retries + 1, notify: notify) }
            }
            return
        }
        let src = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: fd, eventMask: [.write, .extend, .delete, .rename], queue: .main)
        src.setEventHandler { [weak self, unowned src] in
            guard let self else { return }
            if src.data.contains(.delete) || src.data.contains(.rename) {
                src.cancel()
                self.source = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                    self?.start(retries: 0, notify: true)
                }
            } else {
                self.onChange()
            }
        }
        src.setCancelHandler { close(fd) }
        source = src
        src.resume()
        if notify { onChange() }
    }
}
