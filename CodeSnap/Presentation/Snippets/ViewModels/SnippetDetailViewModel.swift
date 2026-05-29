import Foundation
import SwiftUI

/// ViewModel for viewing a single snippet's details.
@MainActor
@Observable
final class SnippetDetailViewModel {
    var snippet: Snippet
    var highlightedCode: AttributedString = AttributedString("")
    var showCopyConfirmation = false
    var showExportSheet = false
    var showShareSheet = false
    var exportedContent = ""
    var selectedExportFormat: ExportFormat = .markdown

    private let snippetUseCases: SnippetUseCases
    private let exportUseCases: ExportUseCases
    private let codeTheme: CodeTheme

    init(
        snippet: Snippet,
        snippetUseCases: SnippetUseCases,
        exportUseCases: ExportUseCases,
        codeTheme: CodeTheme
    ) {
        self.snippet = snippet
        self.snippetUseCases = snippetUseCases
        self.exportUseCases = exportUseCases
        self.codeTheme = codeTheme
    }

    func highlightCode() {
        highlightedCode = snippetUseCases.highlightCode(
            snippet.code,
            language: snippet.language,
            theme: codeTheme
        )
    }

    func copyToClipboard() {
        UIPasteboard.general.string = snippet.code
        showCopyConfirmation = true

        Task {
            try? await Task.sleep(for: .seconds(2))
            showCopyConfirmation = false
        }
    }

    func toggleFavorite() async {
        do {
            snippet = try await snippetUseCases.toggleFavorite(snippet)
        } catch {
            // Silently fail for favorite toggle
        }
    }

    func exportSnippet(format: ExportFormat) {
        exportedContent = exportUseCases.exportSnippet(snippet, format: format)
        selectedExportFormat = format
        showShareSheet = true
    }
}
