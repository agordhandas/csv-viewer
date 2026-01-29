import Foundation

/// Manages recent files persistence using UserDefaults
@MainActor
final class RecentFilesStore: ObservableObject {
    static let shared = RecentFilesStore()

    private let maxRecentFiles = 10
    private let userDefaultsKey = "RecentFiles"

    @Published private(set) var recentFiles: [URL] = []

    private init() {
        loadRecentFiles()
    }

    func addRecentFile(_ url: URL) {
        var files = recentFiles

        // Remove if already exists
        files.removeAll { $0 == url }

        // Add to beginning
        files.insert(url, at: 0)

        // Trim to max
        if files.count > maxRecentFiles {
            files = Array(files.prefix(maxRecentFiles))
        }

        recentFiles = files
        saveRecentFiles()
    }

    func removeRecentFile(_ url: URL) {
        recentFiles.removeAll { $0 == url }
        saveRecentFiles()
    }

    func clearRecentFiles() {
        recentFiles = []
        saveRecentFiles()
    }

    private func loadRecentFiles() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let bookmarks = try? JSONDecoder().decode([Data].self, from: data) else {
            return
        }

        recentFiles = bookmarks.compactMap { bookmark in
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

    private func saveRecentFiles() {
        let bookmarks = recentFiles.compactMap { url -> Data? in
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
