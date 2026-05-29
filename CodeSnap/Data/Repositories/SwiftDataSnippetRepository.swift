import Foundation
import SwiftData

/// SwiftData-backed implementation of SnippetRepository.
/// Uses @ModelActor for safe concurrent access to the SwiftData context.
@ModelActor
actor SwiftDataSnippetRepository: SnippetRepository {

    func fetchAll() async throws -> [Snippet] {
        let descriptor = FetchDescriptor<SDSnippet>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        let results = try modelContext.fetch(descriptor)
        return results.map { $0.toDomain() }
    }

    func fetch(id: UUID) async throws -> Snippet? {
        let predicate = #Predicate<SDSnippet> { $0.id == id }
        var descriptor = FetchDescriptor<SDSnippet>(predicate: predicate)
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first?.toDomain()
    }

    func save(_ snippet: Snippet) async throws {
        let sdSnippet = SDSnippet(from: snippet)
        modelContext.insert(sdSnippet)
        try modelContext.save()
    }

    func update(_ snippet: Snippet) async throws {
        let id = snippet.id
        let predicate = #Predicate<SDSnippet> { $0.id == id }
        var descriptor = FetchDescriptor<SDSnippet>(predicate: predicate)
        descriptor.fetchLimit = 1
        guard let existing = try modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFound
        }
        existing.update(from: snippet)
        try modelContext.save()
    }

    func delete(id: UUID) async throws {
        let predicate = #Predicate<SDSnippet> { $0.id == id }
        var descriptor = FetchDescriptor<SDSnippet>(predicate: predicate)
        descriptor.fetchLimit = 1
        guard let existing = try modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFound
        }
        modelContext.delete(existing)
        try modelContext.save()
    }

    func search(filter: SnippetFilter) async throws -> [Snippet] {
        var allSnippets = try await fetchAll()

        // Filter by search text
        if !filter.searchText.isEmpty {
            let query = filter.searchText.lowercased()
            allSnippets = allSnippets.filter { snippet in
                snippet.title.lowercased().contains(query)
                || snippet.code.lowercased().contains(query)
                || snippet.tags.contains { $0.lowercased().contains(query) }
                || snippet.notes.lowercased().contains(query)
            }
        }

        // Filter by language
        if let language = filter.language {
            allSnippets = allSnippets.filter { $0.language == language }
        }

        // Filter by category
        if let categoryID = filter.categoryID {
            allSnippets = allSnippets.filter { $0.categoryID == categoryID }
        }

        // Filter favorites only
        if filter.favoritesOnly {
            allSnippets = allSnippets.filter { $0.isFavorite }
        }

        // Sort
        switch filter.sortOrder {
        case .dateDescending:
            allSnippets.sort { $0.updatedAt > $1.updatedAt }
        case .dateAscending:
            allSnippets.sort { $0.updatedAt < $1.updatedAt }
        case .titleAscending:
            allSnippets.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .titleDescending:
            allSnippets.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedDescending }
        case .languageAscending:
            allSnippets.sort { $0.language.displayName < $1.language.displayName }
        }

        return allSnippets
    }
}

enum RepositoryError: LocalizedError {
    case notFound
    case saveFailed

    var errorDescription: String? {
        switch self {
        case .notFound: return "The requested item was not found."
        case .saveFailed: return "Failed to save changes."
        }
    }
}
