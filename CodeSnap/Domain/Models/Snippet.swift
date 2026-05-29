import Foundation

/// Domain entity representing a code snippet.
struct Snippet: Identifiable, Equatable, Hashable {
    let id: UUID
    var title: String
    var code: String
    var language: ProgrammingLanguage
    var tags: [String]
    var categoryID: UUID?
    var notes: String
    var isFavorite: Bool
    let createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        code: String,
        language: ProgrammingLanguage = .plain,
        tags: [String] = [],
        categoryID: UUID? = nil,
        notes: String = "",
        isFavorite: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.code = code
        self.language = language
        self.tags = tags
        self.categoryID = categoryID
        self.notes = notes
        self.isFavorite = isFavorite
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// Returns the first N lines of code for preview purposes.
    func codePreview(maxLines: Int = 6) -> String {
        let lines = code.components(separatedBy: "\n")
        let previewLines = Array(lines.prefix(maxLines))
        return previewLines.joined(separator: "\n")
    }
}
