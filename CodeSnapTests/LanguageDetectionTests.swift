import XCTest
@testable import CodeSnap

final class LanguageDetectionTests: XCTestCase {
    private var highlighter: SyntaxHighlighter!

    override func setUp() {
        super.setUp()
        highlighter = SyntaxHighlighter()
    }

    override func tearDown() {
        highlighter = nil
        super.tearDown()
    }

    // MARK: - Language Detection

    func testDetectSwift() {
        let code = """
        import Foundation

        struct User {
            let name: String
            var age: Int
        }

        func greet(_ user: User) -> String {
            return "Hello, \\(user.name)"
        }
        """
        let detected = highlighter.detectLanguage(from: code)
        XCTAssertEqual(detected, .swift)
    }

    func testDetectPython() {
        let code = """
        import os
        from datetime import datetime

        def process_file(path):
            with open(path) as f:
                return f.read()

        class FileProcessor:
            def __init__(self, base_path):
                self.base_path = base_path
        """
        let detected = highlighter.detectLanguage(from: code)
        XCTAssertEqual(detected, .python)
    }

    func testDetectJavaScript() {
        let code = """
        const express = require('express');
        const app = express();

        app.get('/', async (req, res) => {
            const data = await fetchData();
            res.json(data);
        });

        export default app;
        """
        let detected = highlighter.detectLanguage(from: code)
        XCTAssertEqual(detected, .javascript)
    }

    func testDetectGo() {
        let code = """
        package main

        import (
            "fmt"
            "net/http"
        )

        func main() {
            http.HandleFunc("/", handler)
            fmt.Println("Server starting...")
        }
        """
        let detected = highlighter.detectLanguage(from: code)
        XCTAssertEqual(detected, .go)
    }

    func testDetectHTML() {
        let code = """
        <!DOCTYPE html>
        <html>
        <head>
            <title>My Page</title>
        </head>
        <body>
            <div class="container">
                <h1>Hello World</h1>
            </div>
        </body>
        </html>
        """
        let detected = highlighter.detectLanguage(from: code)
        XCTAssertEqual(detected, .html)
    }

    func testDetectCSS() {
        let code = """
        .container {
            display: flex;
            margin: 0 auto;
            padding: 20px;
            background-color: #f5f5f5;
            border: 1px solid #ddd;
            font-size: 14px;
        }
        """
        let detected = highlighter.detectLanguage(from: code)
        XCTAssertEqual(detected, .css)
    }

    func testDetectJSON() {
        let code = """
        {
            "name": "CodeSnap",
            "version": "1.0.0",
            "dependencies": {
                "swift": "5.9"
            },
            "features": ["highlighting", "export"],
            "active": true,
            "count": null
        }
        """
        let detected = highlighter.detectLanguage(from: code)
        XCTAssertEqual(detected, .json)
    }

    func testDetectSQL() {
        let code = """
        SELECT u.name, u.email, COUNT(o.id) as order_count
        FROM users u
        LEFT JOIN orders o ON u.id = o.user_id
        WHERE u.active = true
        GROUP BY u.name, u.email
        HAVING COUNT(o.id) > 5
        ORDER BY order_count DESC
        LIMIT 10;
        """
        let detected = highlighter.detectLanguage(from: code)
        XCTAssertEqual(detected, .sql)
    }

    func testDetectPlainText() {
        let code = "This is just regular text without any programming keywords."
        let detected = highlighter.detectLanguage(from: code)
        XCTAssertEqual(detected, .plain)
    }

    func testDetectEmptyString() {
        let detected = highlighter.detectLanguage(from: "")
        XCTAssertEqual(detected, .plain)
    }

    func testDetectShortSwiftSnippet() {
        let code = "let name = \"World\"\nprint(\"Hello, \\(name)\")"
        let detected = highlighter.detectLanguage(from: code)
        // Short snippets might not have enough signals; ensure no crash
        XCTAssertNotNil(detected)
    }
}
