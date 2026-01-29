import Foundation
import SwiftUI

/// Observable state for a CSV document
@MainActor
@Observable
final class DocumentState {
    var csvDocument: CSVDocument?
    var fileURL: URL?
    var isLoading: Bool = false
    var errorMessage: String?
    var zoomLevel: CGFloat = 1.0
    var reloadToken: UUID = UUID()

    var title: String {
        csvDocument?.title ?? fileURL?.deletingPathExtension().lastPathComponent ?? "Untitled"
    }

    var fileName: String {
        fileURL?.lastPathComponent ?? "Untitled"
    }

    var hasContent: Bool {
        csvDocument != nil
    }

    var rowCount: Int {
        csvDocument?.rowCount ?? 0
    }

    var columnCount: Int {
        csvDocument?.columnCount ?? 0
    }

    init() {}

    init(url: URL) {
        self.fileURL = url
        loadDocument()
    }

    func loadDocument() {
        guard let url = fileURL else { return }

        isLoading = true
        errorMessage = nil

        Task {
            do {
                let document = try CSVParser.parse(url: url)
                self.csvDocument = document
                self.isLoading = false
            } catch {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    func reload() {
        reloadToken = UUID()
        loadDocument()
    }

    func zoomIn() {
        zoomLevel = min(zoomLevel + 0.1, 3.0)
    }

    func zoomOut() {
        zoomLevel = max(zoomLevel - 0.1, 0.5)
    }

    func resetZoom() {
        zoomLevel = 1.0
    }
}
