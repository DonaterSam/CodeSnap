import Foundation

/// Protocol for syntax highlighting engines.
protocol SyntaxHighlighting: Sendable {
    func highlight(code: String, language: ProgrammingLanguage, theme: CodeTheme) -> AttributedString
    func detectLanguage(from code: String) -> ProgrammingLanguage
}
