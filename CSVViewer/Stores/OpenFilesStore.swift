import Foundation

/// Manages session state persistence for open files
@MainActor
final class OpenFilesStore: ObservableObject {
    static let shared = OpenFilesStore()

    private let userDefaultsKey = "OpenFiles"

    @Published private(set) var openFiles: [URL] = []

    private init() {
        loadOpenFiles()
    }

    func setOpenFiles(_ urls: [URL]) {
        openFiles = urls
        saveOpenFiles()
    }

    func addOpenFile(_ url: URL) {
        guard !openFiles.contains(url) else { return }
        openFiles.append(url)
        saveOpenFiles()
    }

    func removeOpenFile(_ url: URL) {
        openFiles.removeAll { $0 == url }
        saveOpenFiles()
    }

    func clearOpenFiles() {
        openFiles = []
        saveOpenFiles()
    }

    private func loadOpenFiles() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let bookmarks = try? JSONDecoder().decode([Data].self, from: data) else {
            return
        }

        openFiles = bookmarks.compactMap { bookmark in
            var isStale = false
            guard let url = try? URL(
                resolvingBookmarkData: bookmark,
                options: .withSecurityScope,
                relativeTo: nil,
                bookmarkDataIsStale: &isStale
            ) else {
                return nil
            }

            // Check if file still exists
            guard FileManager.default.fileExists(atPath: url.path) else {
                return nil
            }

            return url
        }
    }

    private func saveOpenFiles() {
        let bookmarks = openFiles.compactMap { url -> Data? in
            try? url.bookmarkData(
                options: .withSecurityScope,
                includingResourceValuesForKeys: nil,
                relativeTo: nil
            )
        }

        if let data = try? JSONEncoder().encode(bookmarks) {
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        }
    }
}
