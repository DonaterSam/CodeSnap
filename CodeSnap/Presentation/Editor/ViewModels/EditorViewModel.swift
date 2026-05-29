import Foundation
import SwiftUI

/// ViewModel for the snippet editor (create/edit).
@MainActor
@Observable
final class EditorViewModel {
    // MARK: - Form Fields

    var title: String = ""
    var code: String = ""
    var language: ProgrammingLanguage = .plain
    var tagsText: String = ""
    var selectedCategoryID: UUID?
    var notes: String = ""
    var isFavorite: Bool = false

    // MARK: - State

    var isEditing: Bool
    var isSaving = false
    var showValidationError = false
    var validationMessage = ""
    var showDiscardAlert = false
    var didSave = false
    var categories: [Category] = []
    var highlightedPreview: AttributedString = AttributedString("")

    // MARK: - Dependencies

    private let snippetUseCases: SnippetUseCases
    private let categoryUseCases: CategoryUseCases
    private let codeTheme: CodeTheme
    private var existingSnippet: Snippet?

    init(
        snippet: Snippet? = nil,
        snippetUseCases: SnippetUseCases,
        categoryUseCases: CategoryUseCases,
        codeTheme: CodeTheme
    ) {
        self.snippetUseCases = snippetUseCases
        self.categoryUseCases = categoryUseCases
        self.codeTheme = codeTheme
        self.isEditing = snippet != nil
        self.existingSnippet = snippet

        if let snippet {
            title = snippet.title
            code = snippet.code
            language = snippet.language
            tagsText = snippet.tags.joined(separator: ", ")
            selectedCategoryID = snippet.categoryID
            notes = snippet.notes
            isFavorite = snippet.isFavorite
        }
    }

    /// Convenience initializer for creating a snippet from shared text.
    convenience init(
        sharedText: String,
        snippetUseCases: SnippetUseCases,
        categoryUseCases: CategoryUseCases,
        codeTheme: CodeTheme
    ) {
        self.init(
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases,
            codeTheme: codeTheme
        )
        self.code = sharedText
        self.language = snippetUseCases.detectLanguage(from: sharedText)
    }

    var parsedTags: [String] {
        tagsText
            .components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    var hasUnsavedChanges: Bool {
        if let existing = existingSnippet {
            return title != existing.title
                || code != existing.code
                || language != existing.language
                || parsedTags != existing.tags
                || selectedCategoryID != existing.categoryID
                || notes != existing.notes
                || isFavorite != existing.isFavorite
        }
        return !title.isEmpty || !code.isEmpty || !notes.isEmpty || !tagsText.isEmpty
    }

    // MARK: - Actions

    func loadCategories() async {
        do {
            categories = try await categoryUseCases.getAllCategories()
        } catch {
            // Non-critical failure
        }
    }

    func autoDetectLanguage() {
        let detected = snippetUseCases.detectLanguage(from: code)
        if detected != .plain {
            language = detected
        }
    }

    func updatePreview() {
        highlightedPreview = snippetUseCases.highlightCode(code, language: language, theme: codeTheme)
    }

    func save() async -> Bool {
        guard validate() else { return false }

        isSaving = true
        defer { isSaving = false }

        do {
            if isEditing, var existing = existingSnippet {
                existing.title = title
                existing.code = code
                existing.language = language
                existing.tags = parsedTags
                existing.categoryID = selectedCategoryID
                existing.notes = notes
                existing.isFavorite = isFavorite
                try await snippetUseCases.updateSnippet(existing)
            } else {
                _ = try await snippetUseCases.createSnippet(
                    title: title,
                    code: code,
                    language: language,
                    tags: parsedTags,
                    categoryID: selectedCategoryID,
                    notes: notes
                )
            }
            didSave = true
            return true
        } catch {
            validationMessage = error.localizedDescription
            showValidationError = true
            return false
        }
    }

    // MARK: - Validation

    private func validate() -> Bool {
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            validationMessage = "Please enter a title for your snippet."
            showValidationError = true
            return false
        }

        if code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            validationMessage = "Please enter some code."
            showValidationError = true
            return false
        }

        return true
    }
}
