import Foundation

/// Service for exporting and importing snippets in various formats.
final class ExportService: ExportServiceProtocol {

    // MARK: - Export

    func export(_ snippet: Snippet, format: ExportFormat) -> String {
        switch format {
        case .plainText:
            return exportAsPlainText(snippet)
        case .markdown:
            return exportAsMarkdown(snippet)
        case .json:
            return exportAsJSON([snippet])
        }
    }

    func exportMultiple(_ snippets: [Snippet], format: ExportFormat) -> String {
        switch format {
        case .plainText:
            return snippets.map { exportAsPlainText($0) }.joined(separator: "\n\n---\n\n")
        case .markdown:
            return snippets.map { exportAsMarkdown($0) }.joined(separator: "\n\n---\n\n")
        case .json:
            return exportAsJSON(snippets)
        }
    }

    // MARK: - Import

    func importFromJSON(_ jsonString: String) throws -> [Snippet] {
        guard let data = jsonString.data(using: .utf8) else {
            throw ExportError.invalidData
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        // Try decoding as array first, then as single snippet
        if let dtos = try? decoder.decode([SnippetDTO].self, from: data) {
            return dtos.map { $0.toDomain() }
        }

        if let dto = try? decoder.decode(SnippetDTO.self, from: data) {
            return [dto.toDomain()]
        }

        throw ExportError.decodingFailed
    }

    // MARK: - Private

    private func exportAsPlainText(_ snippet: Snippet) -> String {
        var parts: [String] = []
        parts.append("Title: \(snippet.title)")
        parts.append("Language: \(snippet.language.displayName)")

        if !snippet.tags.isEmpty {
            parts.append("Tags: \(snippet.tags.joined(separator: ", "))")
        }
        if !snippet.notes.isEmpty {
            parts.append("Notes: \(snippet.notes)")
        }

        parts.append("")
        parts.append(snippet.code)

        return parts.joined(separator: "\n")
    }

    private func exportAsMarkdown(_ snippet: Snippet) -> String {
        var parts: [String] = []
        parts.append("# \(snippet.title)")
        parts.append("")

        if !snippet.tags.isEmpty {
            let tagsBadges = snippet.tags.map { "`\($0)`" }.joined(separator: " ")
            parts.append("**Tags:** \(tagsBadges)")
            parts.append("")
        }

        parts.append("**Language:** \(snippet.language.displayName)")
        parts.append("")

        if !snippet.notes.isEmpty {
            parts.append("> \(snippet.notes)")
            parts.append("")
        }

        parts.append("```\(snippet.language.markdownIdentifier)")
        parts.append(snippet.code)
        parts.append("```")

        return parts.joined(separator: "\n")
    }

    private func exportAsJSON(_ snippets: [Snippet]) -> String {
        let dtos = snippets.map { SnippetDTO(from: $0) }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        guard let data = try? encoder.encode(dtos),
              let jsonString = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return jsonString
    }
}

// MARK: - DTO for JSON serialization

private struct SnippetDTO: Codable {
    let id: String
    let title: String
    let code: String
    let language: String
    let tags: [String]
    let notes: String
    let isFavorite: Bool
    let createdAt: Date
    let updatedAt: Date

    init(from snippet: Snippet) {
        self.id = snippet.id.uuidString
        self.title = snippet.title
        self.code = snippet.code
        self.language = snippet.language.rawValue
        self.tags = snippet.tags
        self.notes = snippet.notes
        self.isFavorite = snippet.isFavorite
        self.createdAt = snippet.createdAt
        self.updatedAt = snippet.updatedAt
    }

    func toDomain() -> Snippet {
        Snippet(
            id: UUID(uuidString: id) ?? UUID(),
            title: title,
            code: code,
            language: ProgrammingLanguage(rawValue: language) ?? .plain,
            tags: tags,
            notes: notes,
            isFavorite: isFavorite,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

enum ExportError: LocalizedError {
    case invalidData
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidData: return "The provided data is not valid UTF-8."
        case .decodingFailed: return "Failed to decode the JSON data into snippets."
        }
    }
}
