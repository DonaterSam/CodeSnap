import Foundation
import SwiftData
import Observation

/// Central dependency injection container that creates and holds all service instances.
/// Passed through the SwiftUI environment via @Environment(DependencyContainer.self).
@MainActor
@Observable
final class DependencyContainer {
    let modelContainer: ModelContainer

    // Services (stateless, created eagerly)
    let syntaxHighlighter: SyntaxHighlighter
    let exportService: ExportService

    // Repositories (actors, created eagerly)
    let snippetRepository: SnippetRepository
    let categoryRepository: CategoryRepository

    // Use Cases
    let snippetUseCases: SnippetUseCases
    let categoryUseCases: CategoryUseCases
    let exportUseCases: ExportUseCases

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer

        let highlighter = SyntaxHighlighter()
        let export = ExportService()

        self.syntaxHighlighter = highlighter
        self.exportService = export

        let snippetRepo = SwiftDataSnippetRepository(modelContainer: modelContainer)
        let categoryRepo = SwiftDataCategoryRepository(modelContainer: modelContainer)

        self.snippetRepository = snippetRepo
        self.categoryRepository = categoryRepo

        self.snippetUseCases = SnippetUseCases(repository: snippetRepo, highlighter: highlighter)
        self.categoryUseCases = CategoryUseCases(repository: categoryRepo)
        self.exportUseCases = ExportUseCases(exportService: export)
    }

    /// Creates a container for SwiftUI previews with an in-memory store.
    static var preview: DependencyContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(
            for: SDSnippet.self, SDCategory.self,
            configurations: config
        )
        return DependencyContainer(modelContainer: container)
    }
}
