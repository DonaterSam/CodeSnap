import Foundation

/// Supported export formats for snippets.
enum ExportFormat: String, CaseIterable, Identifiable {
    case plainText
    case markdown
    case json

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .plainText: return "Plain Text"
        case .markdown: return "Markdown"
        case .json: return "JSON"
        }
    }

    var fileExtension: String {
        switch self {
        case .plainText: return "txt"
        case .markdown: return "md"
        case .json: return "json"
        }
    }

    var mimeType: String {
        switch self {
        case .plainText: return "text/plain"
        case .markdown: return "text/markdown"
        case .json: return "application/json"
        }
    }
}
