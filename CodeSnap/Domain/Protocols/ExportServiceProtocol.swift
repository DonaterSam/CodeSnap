import Foundation

/// Protocol for snippet export/import operations.
protocol ExportServiceProtocol: Sendable {
    func export(_ snippet: Snippet, format: ExportFormat) -> String
    func exportMultiple(_ snippets: [Snippet], format: ExportFormat) -> String
    func importFromJSON(_ jsonString: String) throws -> [Snippet]
}
