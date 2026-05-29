import Foundation

/// Encapsulates all filter/sort criteria for snippet queries.
struct SnippetFilter: Equatable {
    var searchText: String = ""
    var language: ProgrammingLanguage?
    var categoryID: UUID?
    var favoritesOnly: Bool = false
    var sortOrder: SortOrder = .dateDescending

    enum SortOrder: String, CaseIterable, Identifiable {
        case dateDescending
        case dateAscending
        case titleAscending
        case titleDescending
        case languageAscending

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .dateDescending: return "Newest First"
            case .dateAscending: return "Oldest First"
            case .titleAscending: return "Title A-Z"
            case .titleDescending: return "Title Z-A"
            case .languageAscending: return "Language"
            }
        }
    }

    var isActive: Bool {
        !searchText.isEmpty || language != nil || categoryID != nil || favoritesOnly
    }
}
