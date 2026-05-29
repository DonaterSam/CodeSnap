import Foundation
import SwiftData

/// SwiftData persistent model for a code snippet.
@Model
final class SDSnippet {
    @Attribute(.unique) var id: UUID
    var title: String
    var code: String
    var languageRaw: String
    var tagsRaw: String
    var categoryID: UUID?
    var notes: String
    var isFavorite: Bool
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String = "",
        code: String = "",
        languageRaw: String = ProgrammingLanguage.plain.rawValue,
        tagsRaw: String = "",
        categoryID: UUID? = nil,
        notes: String = "",
        isFavorite: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.code = code
        self.languageRaw = languageRaw
        self.tagsRaw = tagsRaw
        self.categoryID = categoryID
        self.notes = notes
        self.isFavorite = isFavorite
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// Converts from domain model to SwiftData model.
    convenience init(from snippet: Snippet) {
        self.init(
            id: snippet.id,
            title: snippet.title,
            code: snippet.code,
            languageRaw: snippet.language.rawValue,
            tagsRaw: snippet.tags.joined(separator: ","),
            categoryID: snippet.categoryID,
            notes: snippet.notes,
            isFavorite: snippet.isFavorite,
            createdAt: snippet.createdAt,
            updatedAt: snippet.updatedAt
        )
    }

    /// Converts to domain model.
    func toDomain() -> Snippet {
        Snippet(
            id: id,
            title: title,
            code: code,
            language: ProgrammingLanguage(rawValue: languageRaw) ?? .plain,
            tags: tagsRaw.isEmpty ? [] : tagsRaw.components(separatedBy: ","),
            categoryID: categoryID,
            notes: notes,
            isFavorite: isFavorite,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    /// Updates this model from a domain model.
    func update(from snippet: Snippet) {
        title = snippet.title
        code = snippet.code
        languageRaw = snippet.language.rawValue
        tagsRaw = snippet.tags.joined(separator: ",")
        categoryID = snippet.categoryID
        notes = snippet.notes
        isFavorite = snippet.isFavorite
        updatedAt = snippet.updatedAt
    }
}
