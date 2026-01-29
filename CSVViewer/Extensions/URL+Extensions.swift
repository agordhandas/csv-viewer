import Foundation

extension URL {
    /// Check if the URL points to a CSV file
    var isCSVFile: Bool {
        pathExtension.lowercased() == "csv"
    }

    /// Get a display name without the extension
    var displayName: String {
        deletingPathExtension().lastPathComponent
    }

    /// Check if file exists
    var fileExists: Bool {
        FileManager.default.fileExists(atPath: path)
    }

    /// Get file size in bytes
    var fileSize: Int? {
        try? resourceValues(forKeys: [.fileSizeKey]).fileSize
    }

    /// Format file size for display
    var formattedFileSize: String? {
        guard let size = fileSize else { return nil }
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useAll]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(size))
    }
}
