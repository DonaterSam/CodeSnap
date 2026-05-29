import Foundation

/// App-wide constants.
enum AppConstants {
    static let appName = "CodeSnap"
    static let appGroupIdentifier = "group.com.codesnap.app"
    static let maxPreviewLines = 6
    static let maxRecentSnippets = 10
    static let searchDebounceInterval: TimeInterval = 0.3
    static let animationDuration: TimeInterval = 0.25

    /// UserDefaults keys for settings.
    enum Settings {
        static let codeTheme = "settings.codeTheme"
        static let viewMode = "settings.viewMode"
        static let sortOrder = "settings.sortOrder"
        static let appAppearance = "settings.appAppearance"
    }
}
