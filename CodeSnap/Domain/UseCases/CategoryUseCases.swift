import Foundation

/// Use cases for category management operations.
final class CategoryUseCases: Sendable {
    private let repository: CategoryRepository

    init(repository: CategoryRepository) {
        self.repository = repository
    }

    func getAllCategories() async throws -> [Category] {
        try await repository.fetchAll()
    }

    func getCategory(id: UUID) async throws -> Category? {
        try await repository.fetch(id: id)
    }

    func createCategory(name: String, colorHex: String, iconName: String) async throws -> Category {
        let category = Category(name: name, colorHex: colorHex, iconName: iconName)
        try await repository.save(category)
        return category
    }

    func updateCategory(_ category: Category) async throws {
        try await repository.update(category)
    }

    func deleteCategory(id: UUID) async throws {
        try await repository.delete(id: id)
    }
}
