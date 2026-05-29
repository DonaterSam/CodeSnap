import Foundation
import SwiftData

/// SwiftData persistent model for a snippet category.
@Model
final class SDCategory {
    @Attribute(.unique) var id: UUID
    var name: String
    var colorHex: String
    var iconName: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String = "",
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

    convenience init(from category: Category) {
        self.init(
            id: category.id,
            name: category.name,
            colorHex: category.colorHex,
            iconName: category.iconName,
            createdAt: category.createdAt
        )
    }

    func toDomain() -> Category {
        Category(
            id: id,
            name: name,
            colorHex: colorHex,
            iconName: iconName,
            createdAt: createdAt
        )
    }

    func update(from category: Category) {
        name = category.name
        colorHex = category.colorHex
        iconName = category.iconName
    }
}
