import Testing
@testable import CSVViewer

@Suite("CSV Document Tests")
struct CSVDocumentTests {

    @Test("Document properties")
    func documentProperties() throws {
        let csv = """
        name,age,city
        Alice,30,New York
        Bob,25,Los Angeles
        Charlie,35,Chicago
        """

        let document = try CSVParser.parse(content: csv)

        #expect(document.rowCount == 3)
        #expect(document.columnCount == 3)
        #expect(document.fileName == "Untitled")
        #expect(document.title == "Untitled")
    }

    @Test("Value access")
    func valueAccess() throws {
        let csv = """
        a,b,c
        1,2,3
        4,5,6
        """

        let document = try CSVParser.parse(content: csv)

        #expect(document.value(row: 0, column: 0) == "1")
        #expect(document.value(row: 0, column: 1) == "2")
        #expect(document.value(row: 1, column: 2) == "6")
        #expect(document.value(row: 99, column: 0) == nil)
        #expect(document.value(row: 0, column: 99) == nil)
    }

    @Test("Column values")
    func columnValues() throws {
        let csv = """
        name,age
        Alice,30
        Bob,25
        Charlie,35
        """

        let document = try CSVParser.parse(content: csv)

        let names = document.columnValues(0)
        let ages = document.columnValues(1)

        #expect(names == ["Alice", "Bob", "Charlie"])
        #expect(ages == ["30", "25", "35"])
    }

    @Test("Column metadata")
    func columnMetadata() throws {
        let csv = """
        First Name,Last Name,Email
        John,Doe,john@example.com
        """

        let document = try CSVParser.parse(content: csv)

        #expect(document.columns[0].name == "First Name")
        #expect(document.columns[0].index == 0)
        #expect(document.columns[1].name == "Last Name")
        #expect(document.columns[1].index == 1)
        #expect(document.columns[2].name == "Email")
        #expect(document.columns[2].index == 2)
    }

    @Test("Empty column names get default")
    func emptyColumnNames() throws {
        let csv = """
        name,,city
        Alice,30,New York
        """

        let document = try CSVParser.parse(content: csv)

        #expect(document.columns[0].name == "name")
        #expect(document.columns[1].name == "Column 2")
        #expect(document.columns[2].name == "city")
    }
}
