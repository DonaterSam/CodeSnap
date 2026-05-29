import Foundation

/// Domain entity representing a user-created category for organizing snippets.
struct Category: Identifiable, Equatable, Hashable {
    let id: UUID
    var name: String
    var colorHex: String
    var iconName: String
    let createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        colorHex: String = "#007AFF",
        iconName: String = "folder",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.iconName = iconName
        self.createdAt = createdAt
    }
}
