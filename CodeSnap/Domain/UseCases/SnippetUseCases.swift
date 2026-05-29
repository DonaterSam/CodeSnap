import Foundation

/// Use cases for snippet management operations.
final class SnippetUseCases: Sendable {
    private let repository: SnippetRepository
    private let highlighter: SyntaxHighlighting

    init(repository: SnippetRepository, highlighter: SyntaxHighlighting) {
        self.repository = repository
        self.highlighter = highlighter
    }

    func getAllSnippets() async throws -> [Snippet] {
        try await repository.fetchAll()
    }

    func getSnippet(id: UUID) async throws -> Snippet? {
        try await repository.fetch(id: id)
    }

    func createSnippet(
        title: String,
        code: String,
        language: ProgrammingLanguage?,
        tags: [String],
        categoryID: UUID?,
        notes: String
    ) async throws -> Snippet {
        let detectedLanguage = language ?? highlighter.detectLanguage(from: code)
        let snippet = Snippet(
            title: title,
            code: code,
            language: detectedLanguage,
            tags: tags,
            categoryID: categoryID,
            notes: notes
        )
        try await repository.save(snippet)
        return snippet
    }

    func updateSnippet(_ snippet: Snippet) async throws {
        var updated = snippet
        updated.updatedAt = Date()
        try await repository.update(updated)
    }

    func deleteSnippet(id: UUID) async throws {
        try await repository.delete(id: id)
    }

    func toggleFavorite(_ snippet: Snippet) async throws -> Snippet {
        var updated = snippet
        updated.isFavorite.toggle()
        updated.updatedAt = Date()
        try await repository.update(updated)
        return updated
    }

    func searchSnippets(filter: SnippetFilter) async throws -> [Snippet] {
        try await repository.search(filter: filter)
    }

    func highlightCode(_ code: String, language: ProgrammingLanguage, theme: CodeTheme) -> AttributedString {
        highlighter.highlight(code: code, language: language, theme: theme)
    }

    func detectLanguage(from code: String) -> ProgrammingLanguage {
        highlighter.detectLanguage(from: code)
    }
}
