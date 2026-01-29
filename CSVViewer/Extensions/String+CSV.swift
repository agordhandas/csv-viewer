import Foundation

extension String {
    /// Escape a string for CSV output (RFC 4180)
    var csvEscaped: String {
        let needsEscaping = contains(",") || contains("\"") || contains("\n") || contains("\r")
        if needsEscaping {
            let escaped = replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return self
    }

    /// Trim whitespace and newlines
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Check if string represents a number
    var isNumeric: Bool {
        Double(self) != nil
    }

    /// Check if string represents a date
    var looksLikeDate: Bool {
        let datePatterns = [
            #"^\d{4}-\d{2}-\d{2}$"#,  // ISO date
            #"^\d{2}/\d{2}/\d{4}$"#,  // US date
            #"^\d{2}\.\d{2}\.\d{4}$"# // EU date
        ]

        return datePatterns.contains { pattern in
            range(of: pattern, options: .regularExpression) != nil
        }
    }
}
