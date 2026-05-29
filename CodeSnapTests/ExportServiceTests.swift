import XCTest
@testable import CodeSnap

final class ExportServiceTests: XCTestCase {
    private var exportService: ExportService!
    private var sampleSnippet: Snippet!

    override func setUp() {
        super.setUp()
        exportService = ExportService()
        sampleSnippet = Snippet(
            title: "Hello World",
            code: "print(\"Hello, World!\")",
            language: .swift,
            tags: ["swift", "beginner"],
            notes: "A simple greeting program"
        )
    }

    override func tearDown() {
        exportService = nil
        sampleSnippet = nil
        super.tearDown()
    }

    // MARK: - Plain Text Export

    func testExportAsPlainText() {
        let result = exportService.export(sampleSnippet, format: .plainText)
        XCTAssertTrue(result.contains("Title: Hello World"))
        XCTAssertTrue(result.contains("Language: Swift"))
        XCTAssertTrue(result.contains("Tags: swift, beginner"))
        XCTAssertTrue(result.contains("Notes: A simple greeting program"))
        XCTAssertTrue(result.contains("print(\"Hello, World!\")"))
    }

    func testExportAsPlainTextWithoutTags() {
        let snippet = Snippet(title: "Test", code: "x = 1", language: .python)
        let result = exportService.export(snippet, format: .plainText)
        XCTAssertFalse(result.contains("Tags:"))
    }

    // MARK: - Markdown Export

    func testExportAsMarkdown() {
        let result = exportService.export(sampleSnippet, format: .markdown)
        XCTAssertTrue(result.contains("# Hello World"))
        XCTAssertTrue(result.contains("**Language:** Swift"))
        XCTAssertTrue(result.contains("`swift`"))
        XCTAssertTrue(result.contains("`beginner`"))
        XCTAssertTrue(result.contains("```swift"))
        XCTAssertTrue(result.contains("print(\"Hello, World!\")"))
        XCTAssertTrue(result.contains("```"))
    }

    func testExportMarkdownContainsNotes() {
        let result = exportService.export(sampleSnippet, format: .markdown)
        XCTAssertTrue(result.contains("> A simple greeting program"))
    }

    // MARK: - JSON Export

    func testExportAsJSON() {
        let result = exportService.export(sampleSnippet, format: .json)
        XCTAssertTrue(result.contains("\"title\""))
        XCTAssertTrue(result.contains("Hello World"))
        XCTAssertTrue(result.contains("\"language\""))
        XCTAssertTrue(result.contains("swift"))
        XCTAssertTrue(result.contains("\"tags\""))
    }

    func testExportJSONIsValidJSON() {
        let result = exportService.export(sampleSnippet, format: .json)
        let data = result.data(using: .utf8)!
        XCTAssertNoThrow(try JSONSerialization.jsonObject(with: data))
    }

    // MARK: - Multiple Export

    func testExportMultipleSnippets() {
        let snippet2 = Snippet(title: "Goodbye", code: "print(\"Bye\")", language: .swift)
        let result = exportService.exportMultiple([sampleSnippet, snippet2], format: .plainText)
        XCTAssertTrue(result.contains("Hello World"))
        XCTAssertTrue(result.contains("Goodbye"))
        XCTAssertTrue(result.contains("---"))
    }

    func testExportMultipleAsJSON() {
        let snippet2 = Snippet(title: "Goodbye", code: "print(\"Bye\")", language: .swift)
        let result = exportService.exportMultiple([sampleSnippet, snippet2], format: .json)
        let data = result.data(using: .utf8)!
        let parsed = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]]
        XCTAssertEqual(parsed?.count, 2)
    }

    // MARK: - Import

    func testImportFromJSON() throws {
        let json = exportService.export(sampleSnippet, format: .json)
        let imported = try exportService.importFromJSON(json)
        XCTAssertEqual(imported.count, 1)
        XCTAssertEqual(imported.first?.title, "Hello World")
        XCTAssertEqual(imported.first?.language, .swift)
        XCTAssertEqual(imported.first?.tags, ["swift", "beginner"])
    }

    func testImportMultipleFromJSON() throws {
        let snippet2 = Snippet(title: "Test", code: "pass", language: .python, tags: ["python"])
        let json = exportService.exportMultiple([sampleSnippet, snippet2], format: .json)
        let imported = try exportService.importFromJSON(json)
        XCTAssertEqual(imported.count, 2)
    }

    func testImportInvalidJSON() {
        XCTAssertThrowsError(try exportService.importFromJSON("not json at all {{{"))
    }

    func testImportEmptyJSON() {
        let imported = try? exportService.importFromJSON("[]")
        XCTAssertEqual(imported?.count, 0)
    }

    // MARK: - Round-trip

    func testExportImportRoundTrip() throws {
        let json = exportService.export(sampleSnippet, format: .json)
        let imported = try exportService.importFromJSON(json)
        let reimported = imported.first!

        XCTAssertEqual(reimported.title, sampleSnippet.title)
        XCTAssertEqual(reimported.code, sampleSnippet.code)
        XCTAssertEqual(reimported.language, sampleSnippet.language)
        XCTAssertEqual(reimported.tags, sampleSnippet.tags)
        XCTAssertEqual(reimported.notes, sampleSnippet.notes)
        XCTAssertEqual(reimported.isFavorite, sampleSnippet.isFavorite)
    }
}
