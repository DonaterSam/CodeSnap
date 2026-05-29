import XCTest
@testable import CodeSnap

final class SnippetModelTests: XCTestCase {

    func testSnippetCreation() {
        let snippet = Snippet(
            title: "Test",
            code: "print(\"hi\")",
            language: .swift,
            tags: ["test"]
        )

        XCTAssertEqual(snippet.title, "Test")
        XCTAssertEqual(snippet.language, .swift)
        XCTAssertFalse(snippet.isFavorite)
        XCTAssertTrue(snippet.notes.isEmpty)
        XCTAssertNil(snippet.categoryID)
    }

    func testSnippetCodePreview() {
        let code = (1...20).map { "line \($0)" }.joined(separator: "\n")
        let snippet = Snippet(title: "Long", code: code, language: .plain)

        let preview = snippet.codePreview(maxLines: 6)
        let previewLines = preview.components(separatedBy: "\n")
        XCTAssertEqual(previewLines.count, 6)
        XCTAssertEqual(previewLines.first, "line 1")
        XCTAssertEqual(previewLines.last, "line 6")
    }

    func testSnippetCodePreviewShort() {
        let snippet = Snippet(title: "Short", code: "line 1\nline 2", language: .plain)
        let preview = snippet.codePreview(maxLines: 6)
        XCTAssertEqual(preview, "line 1\nline 2")
    }

    func testSnippetEquality() {
        let id = UUID()
        let a = Snippet(id: id, title: "A", code: "1", language: .swift)
        let b = Snippet(id: id, title: "A", code: "1", language: .swift)
        XCTAssertEqual(a, b)
    }

    func testSnippetInequality() {
        let a = Snippet(title: "A", code: "1", language: .swift)
        let b = Snippet(title: "B", code: "2", language: .python)
        XCTAssertNotEqual(a, b)
    }

    // MARK: - Category Model

    func testCategoryCreation() {
        let category = Category(name: "iOS", colorHex: "#007AFF", iconName: "iphone")
        XCTAssertEqual(category.name, "iOS")
        XCTAssertEqual(category.colorHex, "#007AFF")
        XCTAssertEqual(category.iconName, "iphone")
    }

    func testCategoryDefaults() {
        let category = Category(name: "Default")
        XCTAssertEqual(category.colorHex, "#007AFF")
        XCTAssertEqual(category.iconName, "folder")
    }

    // MARK: - Programming Language

    func testLanguageDisplayNames() {
        XCTAssertEqual(ProgrammingLanguage.swift.displayName, "Swift")
        XCTAssertEqual(ProgrammingLanguage.python.displayName, "Python")
        XCTAssertEqual(ProgrammingLanguage.javascript.displayName, "JavaScript")
        XCTAssertEqual(ProgrammingLanguage.go.displayName, "Go")
        XCTAssertEqual(ProgrammingLanguage.html.displayName, "HTML")
        XCTAssertEqual(ProgrammingLanguage.css.displayName, "CSS")
        XCTAssertEqual(ProgrammingLanguage.json.displayName, "JSON")
        XCTAssertEqual(ProgrammingLanguage.sql.displayName, "SQL")
        XCTAssertEqual(ProgrammingLanguage.plain.displayName, "Plain Text")
    }

    func testLanguageFileExtensions() {
        XCTAssertEqual(ProgrammingLanguage.swift.fileExtension, "swift")
        XCTAssertEqual(ProgrammingLanguage.python.fileExtension, "py")
        XCTAssertEqual(ProgrammingLanguage.javascript.fileExtension, "js")
    }

    func testLanguageMarkdownIdentifiers() {
        XCTAssertEqual(ProgrammingLanguage.swift.markdownIdentifier, "swift")
        XCTAssertEqual(ProgrammingLanguage.python.markdownIdentifier, "python")
        XCTAssertEqual(ProgrammingLanguage.plain.markdownIdentifier, "")
    }

    // MARK: - SnippetFilter

    func testFilterIsActive() {
        var filter = SnippetFilter()
        XCTAssertFalse(filter.isActive)

        filter.searchText = "test"
        XCTAssertTrue(filter.isActive)
    }

    func testFilterIsActiveWithLanguage() {
        var filter = SnippetFilter()
        filter.language = .swift
        XCTAssertTrue(filter.isActive)
    }

    func testFilterIsActiveWithFavorites() {
        var filter = SnippetFilter()
        filter.favoritesOnly = true
        XCTAssertTrue(filter.isActive)
    }

    // MARK: - ExportFormat

    func testExportFormatProperties() {
        XCTAssertEqual(ExportFormat.plainText.fileExtension, "txt")
        XCTAssertEqual(ExportFormat.markdown.fileExtension, "md")
        XCTAssertEqual(ExportFormat.json.fileExtension, "json")

        XCTAssertEqual(ExportFormat.json.mimeType, "application/json")
        XCTAssertEqual(ExportFormat.plainText.mimeType, "text/plain")
    }
}
