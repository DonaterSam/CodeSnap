import XCTest
@testable import CodeSnap

final class SyntaxHighlighterTests: XCTestCase {
    private var highlighter: SyntaxHighlighter!

    override func setUp() {
        super.setUp()
        highlighter = SyntaxHighlighter()
    }

    override func tearDown() {
        highlighter = nil
        super.tearDown()
    }

    // MARK: - Basic Highlighting

    func testHighlightSwiftCode() {
        let code = "let x = 42"
        let result = highlighter.highlight(code: code, language: .swift, theme: .xcode)
        XCTAssertFalse(String(result.characters).isEmpty)
        XCTAssertEqual(String(result.characters), code)
    }

    func testHighlightPythonCode() {
        let code = "def hello():\n    print(\"Hello\")"
        let result = highlighter.highlight(code: code, language: .python, theme: .monokai)
        XCTAssertEqual(String(result.characters), code)
    }

    func testHighlightJavaScriptCode() {
        let code = "const greet = (name) => `Hello, ${name}`;"
        let result = highlighter.highlight(code: code, language: .javascript, theme: .xcode)
        XCTAssertEqual(String(result.characters), code)
    }

    func testHighlightGoCode() {
        let code = "func main() {\n    fmt.Println(\"Hello\")\n}"
        let result = highlighter.highlight(code: code, language: .go, theme: .xcode)
        XCTAssertEqual(String(result.characters), code)
    }

    func testHighlightHTMLCode() {
        let code = "<div class=\"container\"><p>Hello</p></div>"
        let result = highlighter.highlight(code: code, language: .html, theme: .xcode)
        XCTAssertEqual(String(result.characters), code)
    }

    func testHighlightCSSCode() {
        let code = ".container { color: red; margin: 10px; }"
        let result = highlighter.highlight(code: code, language: .css, theme: .monokai)
        XCTAssertEqual(String(result.characters), code)
    }

    func testHighlightJSONCode() {
        let code = "{\"name\": \"CodeSnap\", \"version\": 1}"
        let result = highlighter.highlight(code: code, language: .json, theme: .xcode)
        XCTAssertEqual(String(result.characters), code)
    }

    func testHighlightSQLCode() {
        let code = "SELECT name FROM users WHERE id = 1;"
        let result = highlighter.highlight(code: code, language: .sql, theme: .monokai)
        XCTAssertEqual(String(result.characters), code)
    }

    func testHighlightPlainText() {
        let code = "This is just plain text."
        let result = highlighter.highlight(code: code, language: .plain, theme: .xcode)
        XCTAssertEqual(String(result.characters), code)
    }

    // MARK: - Empty and Edge Cases

    func testHighlightEmptyString() {
        let result = highlighter.highlight(code: "", language: .swift, theme: .xcode)
        XCTAssertTrue(String(result.characters).isEmpty)
    }

    func testHighlightSingleLine() {
        let result = highlighter.highlight(code: "return true", language: .swift, theme: .xcode)
        XCTAssertEqual(String(result.characters), "return true")
    }

    func testHighlightMultiLineCode() {
        let code = """
        import Foundation

        func greet(name: String) -> String {
            return "Hello, \\(name)"
        }
        """
        let result = highlighter.highlight(code: code, language: .swift, theme: .xcode)
        XCTAssertEqual(String(result.characters), code)
    }

    // MARK: - Theme Application

    func testXcodeThemeApplied() {
        let code = "let x = 42"
        let result = highlighter.highlight(code: code, language: .swift, theme: .xcode)
        // The result should be a valid AttributedString with the code content preserved
        XCTAssertFalse(String(result.characters).isEmpty)
    }

    func testMonokaiThemeApplied() {
        let code = "let x = 42"
        let result = highlighter.highlight(code: code, language: .swift, theme: .monokai)
        XCTAssertFalse(String(result.characters).isEmpty)
    }

    // MARK: - Comments

    func testSwiftSingleLineComment() {
        let code = "// This is a comment\nlet x = 1"
        let result = highlighter.highlight(code: code, language: .swift, theme: .xcode)
        XCTAssertEqual(String(result.characters), code)
    }

    func testPythonComment() {
        let code = "# This is a comment\nx = 1"
        let result = highlighter.highlight(code: code, language: .python, theme: .xcode)
        XCTAssertEqual(String(result.characters), code)
    }

    func testSQLComment() {
        let code = "-- This is a comment\nSELECT 1;"
        let result = highlighter.highlight(code: code, language: .sql, theme: .xcode)
        XCTAssertEqual(String(result.characters), code)
    }

    // MARK: - Strings

    func testSwiftStringHighlighting() {
        let code = "let name = \"World\""
        let result = highlighter.highlight(code: code, language: .swift, theme: .xcode)
        XCTAssertEqual(String(result.characters), code)
    }

    func testJavaScriptTemplateString() {
        let code = "const msg = `Hello ${name}`"
        let result = highlighter.highlight(code: code, language: .javascript, theme: .xcode)
        XCTAssertEqual(String(result.characters), code)
    }
}
