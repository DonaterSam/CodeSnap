import Foundation
import SwiftData

/// SwiftData-backed implementation of CategoryRepository.
@ModelActor
actor SwiftDataCategoryRepository: CategoryRepository {

    func fetchAll() async throws -> [Category] {
        let descriptor = FetchDescriptor<SDCategory>(
            sortBy: [SortDescriptor(\.name, order: .forward)]
        )
        let results = try modelContext.fetch(descriptor)
        return results.map { $0.toDomain() }
    }

    func fetch(id: UUID) async throws -> Category? {
        let predicate = #Predicate<SDCategory> { $0.id == id }
        var descriptor = FetchDescriptor<SDCategory>(predicate: predicate)
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first?.toDomain()
    }

    func save(_ category: Category) async throws {
        let sdCategory = SDCategory(from: category)
        modelContext.insert(sdCategory)
        try modelContext.save()
    }

    func update(_ category: Category) async throws {
        let id = category.id
        let predicate = #Predicate<SDCategory> { $0.id == id }
        var descriptor = FetchDescriptor<SDCategory>(predicate: predicate)
        descriptor.fetchLimit = 1
        guard let existing = try modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFound
        }
        existing.update(from: category)
        try modelContext.save()
    }

    func delete(id: UUID) async throws {
        let id = id
        let predicate = #Predicate<SDCategory> { $0.id == id }
        var descriptor = FetchDescriptor<SDCategory>(predicate: predicate)
        descriptor.fetchLimit = 1
        guard let existing = try modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFound
        }
        modelContext.delete(existing)
        try modelContext.save()
    }
}
