import Foundation

/// Use cases for snippet export and import operations.
final class ExportUseCases: Sendable {
    private let exportService: ExportServiceProtocol

    init(exportService: ExportServiceProtocol) {
        self.exportService = exportService
    }

    func exportSnippet(_ snippet: Snippet, format: ExportFormat) -> String {
        exportService.export(snippet, format: format)
    }

    func exportSnippets(_ snippets: [Snippet], format: ExportFormat) -> String {
        exportService.exportMultiple(snippets, format: format)
    }

    func importSnippets(from jsonString: String) throws -> [Snippet] {
        try exportService.importFromJSON(jsonString)
    }
}
