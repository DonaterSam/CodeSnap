import SwiftUI

/// Centralized theme constants for the app.
enum AppTheme {
    // MARK: - Colors

    static let accent = Color("AccentColor")
    static let primaryBackground = Color(.systemBackground)
    static let secondaryBackground = Color(.secondarySystemBackground)
    static let tertiaryBackground = Color(.tertiarySystemBackground)
    static let primaryText = Color(.label)
    static let secondaryText = Color(.secondaryLabel)
    static let separator = Color(.separator)

    /// Preset category colors for the user to choose from.
    static let categoryColors: [String] = [
        "#007AFF", "#FF3B30", "#FF9500", "#FFCC00", "#34C759",
        "#00C7BE", "#30B0C7", "#5856D6", "#AF52DE", "#FF2D55",
        "#A2845E", "#8E8E93"
    ]

    /// Available SF Symbol icon names for categories.
    static let categoryIcons: [String] = [
        "folder", "folder.fill", "tray", "archivebox",
        "doc.text", "book", "bookmark", "tag",
        "star", "heart", "bolt", "flame",
        "globe", "cloud", "server.rack", "cpu",
        "lock", "key", "wrench", "gearshape",
        "terminal", "chevron.left.forwardslash.chevron.right",
        "curlybraces", "number"
    ]

    // MARK: - Spacing

    static let paddingSmall: CGFloat = 4
    static let paddingMedium: CGFloat = 8
    static let paddingLarge: CGFloat = 16
    static let paddingExtraLarge: CGFloat = 24

    // MARK: - Corner Radius

    static let cornerRadiusSmall: CGFloat = 6
    static let cornerRadiusMedium: CGFloat = 10
    static let cornerRadiusLarge: CGFloat = 16

    // MARK: - Typography

    static let monoFont = Font.system(.body, design: .monospaced)
    static let monoFontSmall = Font.system(.caption, design: .monospaced)
}
