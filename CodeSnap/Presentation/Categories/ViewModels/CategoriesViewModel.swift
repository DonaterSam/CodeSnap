import Foundation
import SwiftUI

/// ViewModel for the categories management screen.
@MainActor
@Observable
final class CategoriesViewModel {
    var categories: [Category] = []
    var snippetCounts: [UUID: Int] = [:]
    var isLoading = false
    var errorMessage: String?
    var showingAddSheet = false
    var showingEditSheet = false
    var showingDeleteConfirmation = false
    var categoryToEdit: Category?
    var categoryToDelete: Category?

    // Form fields for add/edit
    var formName = ""
    var formColorHex = "#007AFF"
    var formIconName = "folder"

    private let categoryUseCases: CategoryUseCases
    private let snippetUseCases: SnippetUseCases

    init(categoryUseCases: CategoryUseCases, snippetUseCases: SnippetUseCases) {
        self.categoryUseCases = categoryUseCases
        self.snippetUseCases = snippetUseCases
    }

    func loadCategories() async {
        isLoading = true
        errorMessage = nil
        do {
            categories = try await categoryUseCases.getAllCategories()
            await loadSnippetCounts()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func loadSnippetCounts() async {
        do {
            let allSnippets = try await snippetUseCases.getAllSnippets()
            var counts: [UUID: Int] = [:]
            for snippet in allSnippets {
                if let catID = snippet.categoryID {
                    counts[catID, default: 0] += 1
                }
            }
            snippetCounts = counts
        } catch {
            // Non-critical
        }
    }

    func prepareAdd() {
        formName = ""
        formColorHex = "#007AFF"
        formIconName = "folder"
        showingAddSheet = true
    }

    func prepareEdit(_ category: Category) {
        categoryToEdit = category
        formName = category.name
        formColorHex = category.colorHex
        formIconName = category.iconName
        showingEditSheet = true
    }

    func saveCategory() async {
        guard !formName.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        do {
            if let existing = categoryToEdit {
                var updated = existing
                updated.name = formName
                updated.colorHex = formColorHex
                updated.iconName = formIconName
                try await categoryUseCases.updateCategory(updated)
            } else {
                _ = try await categoryUseCases.createCategory(
                    name: formName,
                    colorHex: formColorHex,
                    iconName: formIconName
                )
            }
            await loadCategories()
        } catch {
            errorMessage = error.localizedDescription
        }

        categoryToEdit = nil
        showingAddSheet = false
        showingEditSheet = false
    }

    func confirmDelete(_ category: Category) {
        categoryToDelete = category
        showingDeleteConfirmation = true
    }

    func deleteCategory() async {
        guard let category = categoryToDelete else { return }
        do {
            try await categoryUseCases.deleteCategory(id: category.id)
            categories.removeAll { $0.id == category.id }
            snippetCounts.removeValue(forKey: category.id)
        } catch {
            errorMessage = error.localizedDescription
        }
        categoryToDelete = nil
    }
}
