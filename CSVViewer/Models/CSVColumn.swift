import Foundation

/// Represents metadata about a CSV column
struct CSVColumn: Identifiable, Hashable, Sendable {
    let id: UUID
    let name: String
    let index: Int

    init(name: String, index: Int) {
        self.id = UUID()
        self.name = name.isEmpty ? "Column \(index + 1)" : name
        self.index = index
    }
}
