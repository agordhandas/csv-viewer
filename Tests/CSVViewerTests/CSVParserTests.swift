import Testing
@testable import CSVViewer

@Suite("CSV Parser Tests")
struct CSVParserTests {

    @Test("Parse simple CSV")
    func parseSimpleCSV() throws {
        let csv = """
        name,age,city
        Alice,30,New York
        Bob,25,Los Angeles
        """

        let document = try CSVParser.parse(content: csv)

        #expect(document.columnCount == 3)
        #expect(document.rowCount == 2)
        #expect(document.columns[0].name == "name")
        #expect(document.columns[1].name == "age")
        #expect(document.columns[2].name == "city")
        #expect(document.rows[0] == ["Alice", "30", "New York"])
        #expect(document.rows[1] == ["Bob", "25", "Los Angeles"])
    }

    @Test("Parse CSV with quoted fields")
    func parseQuotedFields() throws {
        let csv = """
        name,description
        Product,"A ""great"" product"
        Service,"Multi
        line"
        """

        let document = try CSVParser.parse(content: csv)

        #expect(document.rowCount == 2)
        #expect(document.rows[0][1] == "A \"great\" product")
        #expect(document.rows[1][1] == "Multi\nline")
    }

    @Test("Parse CSV with commas in quoted fields")
    func parseCommasInQuotedFields() throws {
        let csv = """
        name,address
        John,"123 Main St, Apt 4"
        Jane,"456 Oak Ave, Suite 100"
        """

        let document = try CSVParser.parse(content: csv)

        #expect(document.rowCount == 2)
        #expect(document.rows[0][1] == "123 Main St, Apt 4")
        #expect(document.rows[1][1] == "456 Oak Ave, Suite 100")
    }

    @Test("Detect comma delimiter")
    func detectCommaDelimiter() {
        let csv = """
        a,b,c
        1,2,3
        """

        let delimiter = CSVParser.detectDelimiter(in: csv)
        #expect(delimiter == .comma)
    }

    @Test("Detect semicolon delimiter")
    func detectSemicolonDelimiter() {
        let csv = """
        a;b;c
        1;2;3
        """

        let delimiter = CSVParser.detectDelimiter(in: csv)
        #expect(delimiter == .semicolon)
    }

    @Test("Detect tab delimiter")
    func detectTabDelimiter() {
        let csv = "a\tb\tc\n1\t2\t3"

        let delimiter = CSVParser.detectDelimiter(in: csv)
        #expect(delimiter == .tab)
    }

    @Test("Parse CSV with semicolon delimiter")
    func parseSemicolonDelimiter() throws {
        let csv = """
        name;age;city
        Alice;30;New York
        Bob;25;Los Angeles
        """

        let document = try CSVParser.parse(content: csv)

        #expect(document.delimiter == .semicolon)
        #expect(document.columnCount == 3)
        #expect(document.rows[0] == ["Alice", "30", "New York"])
    }

    @Test("Handle empty CSV")
    func handleEmptyCSV() {
        #expect(throws: CSVParser.ParseError.self) {
            _ = try CSVParser.parse(content: "")
        }
    }

    @Test("Handle CRLF line endings")
    func handleCRLFLineEndings() throws {
        let csv = "name,age\r\nAlice,30\r\nBob,25"

        let document = try CSVParser.parse(content: csv)

        #expect(document.rowCount == 2)
        #expect(document.rows[0] == ["Alice", "30"])
        #expect(document.rows[1] == ["Bob", "25"])
    }

    @Test("Handle trailing newline")
    func handleTrailingNewline() throws {
        let csv = """
        name,age
        Alice,30
        Bob,25

        """

        let document = try CSVParser.parse(content: csv)

        #expect(document.rowCount == 2)
    }

    @Test("Handle uneven rows")
    func handleUnevenRows() throws {
        let csv = """
        a,b,c
        1,2
        1,2,3,4
        """

        let document = try CSVParser.parse(content: csv)

        #expect(document.rowCount == 2)
        // Rows should be normalized to header length
        #expect(document.rows[0].count == 3)
        #expect(document.rows[1].count == 3)
    }

    @Test("Parse CSV with empty fields")
    func parseEmptyFields() throws {
        let csv = """
        a,b,c
        1,,3
        ,2,
        """

        let document = try CSVParser.parse(content: csv)

        #expect(document.rows[0] == ["1", "", "3"])
        #expect(document.rows[1] == ["", "2", ""])
    }

    @Test("Unterminated quote error")
    func unterminatedQuoteError() {
        let csv = """
        name,description
        Product,"Missing end quote
        """

        #expect(throws: CSVParser.ParseError.self) {
            _ = try CSVParser.parse(content: csv)
        }
    }
}
