import Foundation

/// Supported programming languages for syntax highlighting and categorization.
enum ProgrammingLanguage: String, Codable, CaseIterable, Identifiable {
    case swift
    case python
    case javascript
    case go
    case html
    case css
    case json
    case sql
    case plain

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .swift: return "Swift"
        case .python: return "Python"
        case .javascript: return "JavaScript"
        case .go: return "Go"
        case .html: return "HTML"
        case .css: return "CSS"
        case .json: return "JSON"
        case .sql: return "SQL"
        case .plain: return "Plain Text"
        }
    }

    var fileExtension: String {
        switch self {
        case .swift: return "swift"
        case .python: return "py"
        case .javascript: return "js"
        case .go: return "go"
        case .html: return "html"
        case .css: return "css"
        case .json: return "json"
        case .sql: return "sql"
        case .plain: return "txt"
        }
    }

    var iconName: String {
        switch self {
        case .swift: return "swift"
        case .python: return "arrow.trianglehead.turn.up.right.diamond"
        case .javascript: return "j.square"
        case .go: return "g.square"
        case .html: return "chevron.left.forwardslash.chevron.right"
        case .css: return "paintbrush"
        case .json: return "curlybraces"
        case .sql: return "tablecells"
        case .plain: return "doc.text"
        }
    }

    /// Markdown-compatible language identifier for code fences.
    var markdownIdentifier: String {
        switch self {
        case .plain: return ""
        default: return rawValue
        }
    }
}
