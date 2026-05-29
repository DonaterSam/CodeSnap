import Foundation
import SwiftUI

/// ViewModel for the settings screen.
@MainActor
@Observable
final class SettingsViewModel {
    var selectedThemeID: String
    var appAppearance: AppAppearance
    var snippetCount: Int = 0
    var categoryCount: Int = 0
    var showImportPicker = false
    var showImportResult = false
    var importResultMessage = ""
    var importResultSuccess = false

    private let snippetUseCases: SnippetUseCases
    private let categoryUseCases: CategoryUseCases
    private let exportUseCases: ExportUseCases

    enum AppAppearance: String, CaseIterable, Identifiable {
        case system
        case light
        case dark

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .system: return "System"
            case .light: return "Light"
            case .dark: return "Dark"
            }
        }

        var colorScheme: ColorScheme? {
            switch self {
            case .system: return nil
            case .light: return .light
            case .dark: return .dark
            }
        }
    }

    var selectedTheme: CodeTheme {
        CodeTheme.allThemes.first { $0.id == selectedThemeID } ?? .xcode
    }

    init(
        snippetUseCases: SnippetUseCases,
        categoryUseCases: CategoryUseCases,
        exportUseCases: ExportUseCases
    ) {
        self.snippetUseCases = snippetUseCases
        self.categoryUseCases = categoryUseCases
        self.exportUseCases = exportUseCases

        self.selectedThemeID = UserDefaults.standard.string(forKey: AppConstants.Settings.codeTheme) ?? "xcode"
        let appearanceRaw = UserDefaults.standard.string(forKey: AppConstants.Settings.appAppearance) ?? "system"
        self.appAppearance = AppAppearance(rawValue: appearanceRaw) ?? .system
    }

    func loadStats() async {
        do {
            let snippets = try await snippetUseCases.getAllSnippets()
            snippetCount = snippets.count
            let categories = try await categoryUseCases.getAllCategories()
            categoryCount = categories.count
        } catch {
            // Non-critical
        }
    }

    func setTheme(_ theme: CodeTheme) {
        selectedThemeID = theme.id
        UserDefaults.standard.set(theme.id, forKey: AppConstants.Settings.codeTheme)
    }

    func setAppearance(_ appearance: AppAppearance) {
        appAppearance = appearance
        UserDefaults.standard.set(appearance.rawValue, forKey: AppConstants.Settings.appAppearance)
    }

    func exportAll(format: ExportFormat) async -> String? {
        do {
            let snippets = try await snippetUseCases.getAllSnippets()
            guard !snippets.isEmpty else { return nil }
            return exportUseCases.exportSnippets(snippets, format: format)
        } catch {
            return nil
        }
    }

    func importSnippets(from jsonString: String) async {
        do {
            let imported = try exportUseCases.importSnippets(from: jsonString)
            for snippet in imported {
                _ = try await snippetUseCases.createSnippet(
                    title: snippet.title,
                    code: snippet.code,
                    language: snippet.language,
                    tags: snippet.tags,
                    categoryID: snippet.categoryID,
                    notes: snippet.notes
                )
            }
            importResultMessage = "Successfully imported \(imported.count) snippet\(imported.count == 1 ? "" : "s")."
            importResultSuccess = true
        } catch {
            importResultMessage = "Import failed: \(error.localizedDescription)"
            importResultSuccess = false
        }
        showImportResult = true
    }
}
