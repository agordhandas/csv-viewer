import Foundation

/// Represents a parsed CSV document
struct CSVDocument: Sendable {
    let columns: [CSVColumn]
    let rows: [[String]]
    let sourceURL: URL?
    let delimiter: CSVParser.Delimiter

    var rowCount: Int { rows.count }
    var columnCount: Int { columns.count }

    var fileName: String {
        sourceURL?.lastPathComponent ?? "Untitled"
    }

    var title: String {
        sourceURL?.deletingPathExtension().lastPathComponent ?? "Untitled"
    }

    /// Get value at specific row and column
    func value(row: Int, column: Int) -> String? {
        guard row >= 0 && row < rows.count else { return nil }
        guard column >= 0 && column < rows[row].count else { return nil }
        return rows[row][column]
    }

    /// Get all values for a specific column
    func columnValues(_ columnIndex: Int) -> [String] {
        rows.compactMap { row in
            guard columnIndex < row.count else { return nil }
            return row[columnIndex]
        }
    }
}
