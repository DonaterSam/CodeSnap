import Foundation

/// Repository protocol for snippet persistence operations.
protocol SnippetRepository: Sendable {
    func fetchAll() async throws -> [Snippet]
    func fetch(id: UUID) async throws -> Snippet?
    func save(_ snippet: Snippet) async throws
    func update(_ snippet: Snippet) async throws
    func delete(id: UUID) async throws
    func search(filter: SnippetFilter) async throws -> [Snippet]
}
