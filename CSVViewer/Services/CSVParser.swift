import Foundation

/// RFC 4180 compliant CSV parser with auto-detection of delimiters
struct CSVParser {

    enum Delimiter: String, CaseIterable {
        case comma = ","
        case semicolon = ";"
        case tab = "\t"
        case pipe = "|"
    }

    enum ParseError: Error, LocalizedError {
        case emptyContent
        case invalidEncoding
        case unterminatedQuote(line: Int)

        var errorDescription: String? {
            switch self {
            case .emptyContent:
                return "The file is empty"
            case .invalidEncoding:
                return "Unable to read file encoding"
            case .unterminatedQuote(let line):
                return "Unterminated quoted field at line \(line)"
            }
        }
    }

    /// Parse CSV content from a URL
    static func parse(url: URL) throws -> CSVDocument {
        let content = try readContent(from: url)
        return try parse(content: content, sourceURL: url)
    }

    /// Parse CSV content from a string
    static func parse(content: String, sourceURL: URL? = nil) throws -> CSVDocument {
        guard !content.isEmpty else {
            throw ParseError.emptyContent
        }

        let delimiter = detectDelimiter(in: content)
        let rows = try parseRows(content: content, delimiter: delimiter)

        guard !rows.isEmpty else {
            throw ParseError.emptyContent
        }

        let headers = rows[0]
        let columns = headers.enumerated().map { index, name in
            CSVColumn(name: name, index: index)
        }

        let dataRows = rows.dropFirst().map { $0 }

        return CSVDocument(
            columns: columns,
            rows: dataRows,
            sourceURL: sourceURL,
            delimiter: delimiter
        )
    }

    /// Read file content with encoding detection
    private static func readContent(from url: URL) throws -> String {
        // Try UTF-8 first
        if let content = try? String(contentsOf: url, encoding: .utf8) {
            return content
        }

        // Try other common encodings
        let encodings: [String.Encoding] = [
            .isoLatin1,
            .windowsCP1252,
            .macOSRoman,
            .utf16
        ]

        for encoding in encodings {
            if let content = try? String(contentsOf: url, encoding: encoding) {
                return content
            }
        }

        throw ParseError.invalidEncoding
    }

    /// Auto-detect the delimiter by analyzing the first few lines
    static func detectDelimiter(in content: String) -> Delimiter {
        let sampleLines = content.components(separatedBy: .newlines).prefix(10)
        let sample = sampleLines.joined(separator: "\n")

        var scores: [Delimiter: Int] = [:]

        for delimiter in Delimiter.allCases {
            let count = countDelimiter(delimiter, in: sample)
            scores[delimiter] = count
        }

        // Check for consistent column counts
        for delimiter in Delimiter.allCases {
            let lineCounts = sampleLines.compactMap { line -> Int? in
                guard !line.isEmpty else { return nil }
                return countFieldsInLine(line, delimiter: delimiter)
            }

            if lineCounts.count >= 2 {
                let first = lineCounts[0]
                let allSame = lineCounts.allSatisfy { $0 == first }
                if allSame && first > 1 {
                    scores[delimiter, default: 0] += 100 * first
                }
            }
        }

        return scores.max(by: { $0.value < $1.value })?.key ?? .comma
    }

    private static func countDelimiter(_ delimiter: Delimiter, in content: String) -> Int {
        var count = 0
        var inQuotes = false

        for char in content {
            if char == "\"" {
                inQuotes.toggle()
            } else if !inQuotes && String(char) == delimiter.rawValue {
                count += 1
            }
        }

        return count
    }

    private static func countFieldsInLine(_ line: String, delimiter: Delimiter) -> Int {
        var count = 1
        var inQuotes = false

        for char in line {
            if char == "\"" {
                inQuotes.toggle()
            } else if !inQuotes && String(char) == delimiter.rawValue {
                count += 1
            }
        }

        return count
    }

    /// Parse CSV content into rows of string arrays
    private static func parseRows(content: String, delimiter: Delimiter) throws -> [[String]] {
        var rows: [[String]] = []
        var currentRow: [String] = []
        var currentField = ""
        var inQuotes = false
        var lineNumber = 1

        let delimChar = Character(delimiter.rawValue)
        var index = content.startIndex

        while index < content.endIndex {
            let char = content[index]

            if char == "\"" {
                let nextIndex = content.index(after: index)
                if inQuotes && nextIndex < content.endIndex && content[nextIndex] == "\"" {
                    // Escaped quote
                    currentField.append("\"")
                    index = nextIndex
                } else {
                    inQuotes.toggle()
                }
            } else if char == delimChar && !inQuotes {
                currentRow.append(currentField)
                currentField = ""
            } else if char.isNewline && !inQuotes {
                // Handle any newline character (including \r\n grapheme cluster, \n, or \r)
                currentRow.append(currentField)
                if !currentRow.isEmpty && !(currentRow.count == 1 && currentRow[0].isEmpty) {
                    rows.append(currentRow)
                }
                currentRow = []
                currentField = ""
                lineNumber += 1
            } else {
                currentField.append(char)
            }

            index = content.index(after: index)
        }

        // Handle last field and row
        if inQuotes {
            throw ParseError.unterminatedQuote(line: lineNumber)
        }

        currentRow.append(currentField)
        if !currentRow.isEmpty && !(currentRow.count == 1 && currentRow[0].isEmpty) {
            rows.append(currentRow)
        }

        // Normalize row lengths to match header
        if let headerCount = rows.first?.count {
            rows = rows.map { row in
                if row.count < headerCount {
                    return row + Array(repeating: "", count: headerCount - row.count)
                } else if row.count > headerCount {
                    return Array(row.prefix(headerCount))
                }
                return row
            }
        }

        return rows
    }
}
