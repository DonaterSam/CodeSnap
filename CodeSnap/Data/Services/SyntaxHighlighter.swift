import Foundation
import SwiftUI

/// Token types recognized by the syntax highlighter.
enum TokenType {
    case keyword
    case string
    case comment
    case number
    case type
    case function
    case `operator`
    case attribute
    case tag
    case property
    case plain
}

/// A single token produced by the tokenizer.
struct Token {
    let range: Range<String.Index>
    let type: TokenType
}

/// Regex-based syntax highlighter supporting multiple languages.
/// Each language has its own set of patterns that are applied in priority order
/// (comments and strings first, then keywords, etc.) to avoid false matches.
final class SyntaxHighlighter: SyntaxHighlighting, @unchecked Sendable {

    // MARK: - Language Definitions

    private struct LanguageDefinition {
        let keywords: Set<String>
        let typeKeywords: Set<String>
        let patterns: [(NSRegularExpression, TokenType)]

        /// Builds a full pattern list with shared constructs (comments, strings, numbers)
        /// prepended so they take priority.
        static func build(
            keywords: [String],
            typeKeywords: [String] = [],
            extraPatterns: [(String, TokenType)] = [],
            singleLineComment: String? = "//",
            multiLineComment: (String, String)? = ("/*", "*/"),
            stringDelimiters: [String] = ["\"", "'"],
            hasTemplateStrings: Bool = false
        ) -> LanguageDefinition {
            var patterns: [(NSRegularExpression, TokenType)] = []

            // Multi-line comments (highest priority)
            if let (open, close) = multiLineComment {
                let escapedOpen = NSRegularExpression.escapedPattern(for: open)
                let escapedClose = NSRegularExpression.escapedPattern(for: close)
                if let regex = try? NSRegularExpression(
                    pattern: "\(escapedOpen)[\\s\\S]*?\(escapedClose)",
                    options: [.dotMatchesLineSeparators]
                ) {
                    patterns.append((regex, .comment))
                }
            }

            // Single-line comments
            if let comment = singleLineComment {
                let escaped = NSRegularExpression.escapedPattern(for: comment)
                if let regex = try? NSRegularExpression(pattern: "\(escaped).*$", options: [.anchorsMatchLines]) {
                    patterns.append((regex, .comment))
                }
            }

            // Template strings (backtick)
            if hasTemplateStrings {
                if let regex = try? NSRegularExpression(pattern: "`[^`]*`", options: [.dotMatchesLineSeparators]) {
                    patterns.append((regex, .string))
                }
            }

            // Strings
            for delimiter in stringDelimiters {
                let escaped = NSRegularExpression.escapedPattern(for: delimiter)
                // Handles escaped delimiters inside strings
                if let regex = try? NSRegularExpression(
                    pattern: "\(escaped)(?:[^\(escaped)\\\\]|\\\\.)*\(escaped)",
                    options: []
                ) {
                    patterns.append((regex, .string))
                }
            }

            // Extra language-specific patterns (before keyword matching)
            for (pattern, type) in extraPatterns {
                if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
                    patterns.append((regex, type))
                }
            }

            // Numbers (integers, floats, hex, binary)
            if let regex = try? NSRegularExpression(
                pattern: "\\b(?:0[xX][0-9a-fA-F]+|0[bB][01]+|0[oO][0-7]+|\\d+\\.\\d+(?:[eE][+-]?\\d+)?|\\d+)\\b",
                options: []
            ) {
                patterns.append((regex, .number))
            }

            // Type keywords
            if !typeKeywords.isEmpty {
                let joined = typeKeywords.map { NSRegularExpression.escapedPattern(for: $0) }.joined(separator: "|")
                if let regex = try? NSRegularExpression(pattern: "\\b(?:\(joined))\\b", options: []) {
                    patterns.append((regex, .type))
                }
            }

            // Language keywords
            if !keywords.isEmpty {
                let joined = keywords.map { NSRegularExpression.escapedPattern(for: $0) }.joined(separator: "|")
                if let regex = try? NSRegularExpression(pattern: "\\b(?:\(joined))\\b", options: []) {
                    patterns.append((regex, .keyword))
                }
            }

            // Function calls: identifier followed by (
            if let regex = try? NSRegularExpression(pattern: "\\b([a-zA-Z_]\\w*)(?=\\s*\\()", options: []) {
                patterns.append((regex, .function))
            }

            return LanguageDefinition(
                keywords: Set(keywords),
                typeKeywords: Set(typeKeywords),
                patterns: patterns
            )
        }
    }

    // MARK: - Language Pattern Definitions

    private let definitions: [ProgrammingLanguage: LanguageDefinition] = {
        var defs: [ProgrammingLanguage: LanguageDefinition] = [:]

        defs[.swift] = .build(
            keywords: [
                "import", "func", "var", "let", "if", "else", "guard", "return", "switch",
                "case", "default", "for", "while", "repeat", "break", "continue", "in",
                "class", "struct", "enum", "protocol", "extension", "typealias", "associatedtype",
                "init", "deinit", "self", "Self", "super", "nil", "true", "false",
                "try", "catch", "throw", "throws", "rethrows", "async", "await",
                "public", "private", "fileprivate", "internal", "open", "static", "final",
                "override", "mutating", "nonmutating", "lazy", "weak", "unowned",
                "where", "some", "any", "as", "is", "do", "defer",
                "get", "set", "willSet", "didSet", "inout", "convenience", "required"
            ],
            typeKeywords: [
                "String", "Int", "Double", "Float", "Bool", "Array", "Dictionary",
                "Set", "Optional", "Result", "Void", "Any", "AnyObject",
                "UUID", "Date", "Data", "URL", "Error", "Codable", "Hashable",
                "Equatable", "Identifiable", "Sendable", "ObservableObject"
            ],
            extraPatterns: [
                // Attributes like @State, @Published, @MainActor
                ("@\\w+", .attribute),
                // String interpolation
                ("#?\"\"\"[\\s\\S]*?\"\"\"#?", .string),
            ]
        )

        defs[.python] = .build(
            keywords: [
                "def", "class", "if", "elif", "else", "for", "while", "return", "import",
                "from", "as", "try", "except", "finally", "raise", "with", "pass",
                "break", "continue", "and", "or", "not", "is", "in", "lambda",
                "yield", "global", "nonlocal", "assert", "del", "True", "False", "None",
                "async", "await", "match", "case"
            ],
            typeKeywords: [
                "int", "float", "str", "bool", "list", "dict", "tuple", "set",
                "bytes", "type", "object", "Exception", "ValueError", "TypeError",
                "KeyError", "IndexError", "RuntimeError"
            ],
            extraPatterns: [
                // Decorators
                ("@\\w+(?:\\.\\w+)*", .attribute),
                // Triple-quoted strings
                ("\"\"\"[\\s\\S]*?\"\"\"", .string),
                ("'''[\\s\\S]*?'''", .string),
                // f-strings (simplified)
                ("f\"[^\"]*\"", .string),
                ("f'[^']*'", .string),
            ],
            singleLineComment: "#",
            multiLineComment: nil
        )

        defs[.javascript] = .build(
            keywords: [
                "var", "let", "const", "function", "return", "if", "else", "for", "while",
                "do", "switch", "case", "default", "break", "continue", "new", "delete",
                "typeof", "instanceof", "in", "of", "try", "catch", "finally", "throw",
                "class", "extends", "super", "this", "import", "export", "from", "as",
                "async", "await", "yield", "true", "false", "null", "undefined",
                "static", "get", "set", "constructor"
            ],
            typeKeywords: [
                "Array", "Object", "String", "Number", "Boolean", "Function",
                "Promise", "Map", "Set", "Symbol", "RegExp", "Date", "Error",
                "JSON", "Math", "console", "document", "window"
            ],
            extraPatterns: [
                // Arrow functions
                ("=>", .operator),
                // Regex literals (simplified)
                ("/(?!\\/)[^/\\n]+/[gimsuy]*", .string),
            ],
            hasTemplateStrings: true
        )

        defs[.go] = .build(
            keywords: [
                "break", "default", "func", "interface", "select", "case", "defer",
                "go", "map", "struct", "chan", "else", "goto", "package", "switch",
                "const", "fallthrough", "if", "range", "type", "continue", "for",
                "import", "return", "var", "true", "false", "nil", "iota"
            ],
            typeKeywords: [
                "int", "int8", "int16", "int32", "int64",
                "uint", "uint8", "uint16", "uint32", "uint64",
                "float32", "float64", "complex64", "complex128",
                "string", "bool", "byte", "rune", "error", "any",
                "uintptr"
            ],
            extraPatterns: [
                // Raw string literals
                ("`[^`]*`", .string),
                // Short variable declaration
                (":=", .operator),
            ]
        )

        defs[.html] = .build(
            keywords: [],
            typeKeywords: [],
            extraPatterns: [
                // HTML comments
                ("<!--[\\s\\S]*?-->", .comment),
                // DOCTYPE
                ("<!DOCTYPE[^>]*>", .keyword),
                // Tags (opening/closing)
                ("</?\\w[^>]*>", .tag),
                // Attribute names inside tags
                ("\\b[a-zA-Z-]+(?=\\s*=)", .attribute),
                // Attribute values
                ("=[\\s]*\"[^\"]*\"", .string),
                ("=[\\s]*'[^']*'", .string),
                // Entity references
                ("&\\w+;", .number),
            ],
            singleLineComment: nil,
            multiLineComment: nil,
            stringDelimiters: []
        )

        defs[.css] = .build(
            keywords: [
                "important", "inherit", "initial", "unset", "revert"
            ],
            typeKeywords: [],
            extraPatterns: [
                // Selectors (class, id, tag)
                ("^\\s*[.#]?[a-zA-Z][a-zA-Z0-9_-]*(?=[\\s{,:])", .tag),
                // Pseudo-classes and pseudo-elements
                (":{1,2}[a-zA-Z-]+", .attribute),
                // Properties
                ("\\b[a-zA-Z-]+(?=\\s*:)", .property),
                // Values with units
                ("\\b\\d+(?:\\.\\d+)?(?:px|em|rem|%|vh|vw|pt|cm|mm|in|deg|s|ms)\\b", .number),
                // Color hex values
                ("#[0-9a-fA-F]{3,8}\\b", .number),
                // @-rules
                ("@[a-zA-Z-]+", .keyword),
                // URLs
                ("url\\([^)]*\\)", .string),
            ],
            multiLineComment: ("/*", "*/"),
            stringDelimiters: ["\"", "'"]
        )

        defs[.json] = .build(
            keywords: ["true", "false", "null"],
            typeKeywords: [],
            extraPatterns: [
                // Property keys
                ("\"[^\"]*\"(?=\\s*:)", .property),
            ],
            singleLineComment: nil,
            multiLineComment: nil,
            stringDelimiters: ["\""]
        )

        defs[.sql] = .build(
            keywords: [
                "SELECT", "FROM", "WHERE", "INSERT", "INTO", "VALUES", "UPDATE", "SET",
                "DELETE", "CREATE", "TABLE", "ALTER", "DROP", "INDEX", "VIEW",
                "JOIN", "INNER", "LEFT", "RIGHT", "OUTER", "FULL", "CROSS", "ON",
                "AND", "OR", "NOT", "IN", "BETWEEN", "LIKE", "IS", "NULL",
                "AS", "ORDER", "BY", "ASC", "DESC", "GROUP", "HAVING", "LIMIT",
                "OFFSET", "UNION", "ALL", "DISTINCT", "EXISTS", "CASE", "WHEN",
                "THEN", "ELSE", "END", "PRIMARY", "KEY", "FOREIGN", "REFERENCES",
                "CONSTRAINT", "DEFAULT", "CHECK", "UNIQUE", "CASCADE",
                "BEGIN", "COMMIT", "ROLLBACK", "TRANSACTION", "GRANT", "REVOKE",
                // Also match lowercase
                "select", "from", "where", "insert", "into", "values", "update", "set",
                "delete", "create", "table", "alter", "drop", "index", "view",
                "join", "inner", "left", "right", "outer", "full", "cross", "on",
                "and", "or", "not", "in", "between", "like", "is", "null",
                "as", "order", "by", "asc", "desc", "group", "having", "limit",
                "offset", "union", "all", "distinct", "exists", "case", "when",
                "then", "else", "end", "primary", "key", "foreign", "references",
                "constraint", "default", "check", "unique", "cascade",
                "begin", "commit", "rollback", "transaction", "grant", "revoke"
            ],
            typeKeywords: [
                "INT", "INTEGER", "BIGINT", "SMALLINT", "FLOAT", "DOUBLE", "DECIMAL",
                "NUMERIC", "VARCHAR", "CHAR", "TEXT", "BOOLEAN", "DATE", "TIMESTAMP",
                "BLOB", "SERIAL", "UUID",
                "int", "integer", "bigint", "smallint", "float", "double", "decimal",
                "numeric", "varchar", "char", "text", "boolean", "date", "timestamp",
                "blob", "serial", "uuid"
            ],
            singleLineComment: "--",
            stringDelimiters: ["'"]
        )

        return defs
    }()

    // MARK: - SyntaxHighlighting Protocol

    func highlight(code: String, language: ProgrammingLanguage, theme: CodeTheme) -> AttributedString {
        guard language != .plain else {
            var result = AttributedString(code)
            result.foregroundColor = theme.textColor
            result.font = .system(.body, design: .monospaced)
            return result
        }

        guard let definition = definitions[language] else {
            var result = AttributedString(code)
            result.foregroundColor = theme.textColor
            result.font = .system(.body, design: .monospaced)
            return result
        }

        let tokens = tokenize(code: code, definition: definition)
        return buildAttributedString(code: code, tokens: tokens, theme: theme)
    }

    func detectLanguage(from code: String) -> ProgrammingLanguage {
        let scores = ProgrammingLanguage.allCases
            .filter { $0 != .plain }
            .map { (language: $0, score: calculateScore(code: code, language: $0)) }
            .sorted { $0.score > $1.score }

        guard let best = scores.first, best.score > 0 else {
            return .plain
        }
        return best.language
    }

    // MARK: - Tokenization

    private func tokenize(code: String, definition: LanguageDefinition) -> [Token] {
        let nsRange = NSRange(code.startIndex..<code.endIndex, in: code)
        var coveredRanges: [Range<String.Index>] = []
        var tokens: [Token] = []

        for (regex, tokenType) in definition.patterns {
            let matches = regex.matches(in: code, options: [], range: nsRange)
            for match in matches {
                guard let range = Range(match.range, in: code) else { continue }

                // Skip if this range overlaps with any already-covered range.
                // Earlier patterns (comments, strings) have higher priority.
                let overlaps = coveredRanges.contains { existing in
                    range.overlaps(existing)
                }
                guard !overlaps else { continue }

                tokens.append(Token(range: range, type: tokenType))
                coveredRanges.append(range)
            }
        }

        // Sort tokens by position for ordered rendering
        tokens.sort { $0.range.lowerBound < $1.range.lowerBound }
        return tokens
    }

    private func buildAttributedString(code: String, tokens: [Token], theme: CodeTheme) -> AttributedString {
        var result = AttributedString(code)
        result.foregroundColor = theme.textColor
        result.font = .system(.body, design: .monospaced)

        for token in tokens {
            guard let attrRange = convertRange(token.range, in: code, attributedString: result) else {
                continue
            }
            result[attrRange].foregroundColor = color(for: token.type, theme: theme)
        }

        return result
    }

    private func convertRange(
        _ range: Range<String.Index>,
        in string: String,
        attributedString: AttributedString
    ) -> Range<AttributedString.Index>? {
        let start = string.distance(from: string.startIndex, to: range.lowerBound)
        let length = string.distance(from: range.lowerBound, to: range.upperBound)

        let attrStart = attributedString.index(attributedString.startIndex, offsetByCharacters: start)
        let attrEnd = attributedString.index(attrStart, offsetByCharacters: length)

        return attrStart..<attrEnd
    }

    private func color(for tokenType: TokenType, theme: CodeTheme) -> Color {
        switch tokenType {
        case .keyword: return theme.keywordColor
        case .string: return theme.stringColor
        case .comment: return theme.commentColor
        case .number: return theme.numberColor
        case .type: return theme.typeColor
        case .function: return theme.functionColor
        case .operator: return theme.operatorColor
        case .attribute: return theme.attributeColor
        case .tag: return theme.tagColor
        case .property: return theme.propertyColor
        case .plain: return theme.textColor
        }
    }

    // MARK: - Language Detection

    /// Keyword-based heuristic scoring for language detection.
    private let detectionKeywords: [ProgrammingLanguage: [String]] = [
        .swift: ["import Foundation", "import SwiftUI", "import UIKit", "func ", "var ", "let ",
                 "guard ", "struct ", "class ", "@State", "@Published", "@Observable",
                 "protocol ", "extension ", "enum ", "-> ", "async ", "await "],
        .python: ["def ", "import ", "from ", "class ", "elif ", "self.", "__init__",
                  "print(", "range(", "lambda ", "yield ", "with ", "except:",
                  "if __name__", "# ", "pip install"],
        .javascript: ["function ", "const ", "let ", "var ", "=>", "console.log",
                      "document.", "window.", "require(", "module.exports",
                      "async ", "await ", ".then(", ".catch(", "import {",
                      "export default", "export const", "npm "],
        .go: ["package ", "func ", "import (", "fmt.", ":= ", "go func",
              "chan ", "defer ", "goroutine", "interface{", "struct {",
              "err != nil", "func main()", "log."],
        .html: ["<!DOCTYPE", "<html", "<head", "<body", "<div", "<span",
                "<p>", "<a ", "<img ", "<script", "<style", "<link",
                "class=\"", "id=\"", "</"],
        .css: ["color:", "background", "margin:", "padding:", "display:",
               "font-size:", "border:", "width:", "height:", "@media",
               "flex", "grid", "position:", "z-index:", ".class", "#id"],
        .json: ["\":", "\":{", "\":[", "\":\"", "\": \"", "\": {", "\": [",
                "null", "true", "false"],
        .sql: ["SELECT ", "FROM ", "WHERE ", "INSERT ", "CREATE TABLE",
               "ALTER TABLE", "DROP TABLE", "JOIN ", "GROUP BY",
               "ORDER BY", "HAVING ", "UPDATE ", "DELETE FROM"]
    ]

    private func calculateScore(code: String, language: ProgrammingLanguage) -> Int {
        guard let keywords = detectionKeywords[language] else { return 0 }

        var score = 0
        let codeForSearch: String
        // SQL keywords are case-insensitive, check uppercase
        if language == .sql {
            codeForSearch = code.uppercased()
        } else {
            codeForSearch = code
        }

        for keyword in keywords {
            let searchKeyword = language == .sql ? keyword.uppercased() : keyword
            if codeForSearch.contains(searchKeyword) {
                score += 1
            }
        }

        // Bonus for structural patterns
        switch language {
        case .json:
            // JSON typically starts with { or [
            let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.hasPrefix("{") || trimmed.hasPrefix("[") {
                score += 2
            }
        case .html:
            if code.contains("</") && code.contains(">") {
                score += 2
            }
        case .swift:
            if code.contains("import ") && (code.contains("struct ") || code.contains("class ") || code.contains("func ")) {
                score += 2
            }
        default:
            break
        }

        return score
    }
}
