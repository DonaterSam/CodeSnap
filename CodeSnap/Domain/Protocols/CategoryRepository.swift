import Foundation

/// Repository protocol for category persistence operations.
protocol CategoryRepository: Sendable {
    func fetchAll() async throws -> [Category]
    func fetch(id: UUID) async throws -> Category?
    func save(_ category: Category) async throws
    func update(_ category: Category) async throws
    func delete(id: UUID) async throws
}
