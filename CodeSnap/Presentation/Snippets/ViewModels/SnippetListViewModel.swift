import Foundation
import SwiftUI

/// ViewModel for the main snippet list screen.
@MainActor
@Observable
final class SnippetListViewModel {
    // MARK: - Published State

    var snippets: [Snippet] = []
    var filter = SnippetFilter()
    var isLoading = false
    var errorMessage: String?
    var showingDeleteConfirmation = false
    var snippetToDelete: Snippet?
    var isGridView = false

    // MARK: - Dependencies

    private let snippetUseCases: SnippetUseCases
    private let categoryUseCases: CategoryUseCases

    var categories: [Category] = []

    init(snippetUseCases: SnippetUseCases, categoryUseCases: CategoryUseCases) {
        self.snippetUseCases = snippetUseCases
        self.categoryUseCases = categoryUseCases
        loadViewMode()
    }

    // MARK: - Actions

    func loadSnippets() async {
        isLoading = true
        errorMessage = nil
        do {
            if filter.isActive {
                snippets = try await snippetUseCases.searchSnippets(filter: filter)
            } else {
                var allFilter = SnippetFilter()
                allFilter.sortOrder = filter.sortOrder
                snippets = try await snippetUseCases.searchSnippets(filter: allFilter)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func loadCategories() async {
        do {
            categories = try await categoryUseCases.getAllCategories()
        } catch {
            // Categories are supplementary; don't block the main list
        }
    }

    func deleteSnippet(_ snippet: Snippet) async {
        do {
            try await snippetUseCases.deleteSnippet(id: snippet.id)
            snippets.removeAll { $0.id == snippet.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleFavorite(_ snippet: Snippet) async {
        do {
            let updated = try await snippetUseCases.toggleFavorite(snippet)
            if let index = snippets.firstIndex(where: { $0.id == updated.id }) {
                snippets[index] = updated
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func confirmDelete(_ snippet: Snippet) {
        snippetToDelete = snippet
        showingDeleteConfirmation = true
    }

    func toggleViewMode() {
        isGridView.toggle()
        saveViewMode()
    }

    func category(for snippet: Snippet) -> Category? {
        guard let categoryID = snippet.categoryID else { return nil }
        return categories.first { $0.id == categoryID }
    }

    func clearFilters() {
        filter = SnippetFilter()
        filter.sortOrder = .dateDescending
    }

    // MARK: - Persistence

    private func loadViewMode() {
        isGridView = UserDefaults.standard.bool(forKey: AppConstants.Settings.viewMode)
    }

    private func saveViewMode() {
        UserDefaults.standard.set(isGridView, forKey: AppConstants.Settings.viewMode)
    }
}
