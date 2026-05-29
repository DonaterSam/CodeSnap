import SwiftUI

/// Displays syntax-highlighted code with line numbers.
struct SyntaxHighlightedCodeView: View {
    let code: String
    let language: ProgrammingLanguage
    let theme: CodeTheme
    let showLineNumbers: Bool
    let maxLines: Int?

    @State private var highlightedCode: AttributedString = AttributedString("")
    @Environment(DependencyContainer.self) private var container

    init(
        code: String,
        language: ProgrammingLanguage,
        theme: CodeTheme,
        showLineNumbers: Bool = true,
        maxLines: Int? = nil
    ) {
        self.code = code
        self.language = language
        self.theme = theme
        self.showLineNumbers = showLineNumbers
        self.maxLines = maxLines
    }

    private var displayCode: String {
        if let maxLines {
            let lines = code.components(separatedBy: "\n")
            return Array(lines.prefix(maxLines)).joined(separator: "\n")
        }
        return code
    }

    private var lineCount: Int {
        displayCode.components(separatedBy: "\n").count
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 0) {
                if showLineNumbers {
                    lineNumbersView
                }
                codeTextView
            }
        }
        .background(theme.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusMedium, style: .continuous))
        .task(id: "\(code.hashValue)-\(language.rawValue)-\(theme.id)") {
            highlightedCode = container.syntaxHighlighter.highlight(
                code: displayCode,
                language: language,
                theme: theme
            )
        }
    }

    private var lineNumbersView: some View {
        VStack(alignment: .trailing, spacing: 0) {
            ForEach(1...max(lineCount, 1), id: \.self) { number in
                Text("\(number)")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(theme.lineNumberColor)
                    .frame(minWidth: 30, alignment: .trailing)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, AppTheme.paddingMedium)
        .padding(.horizontal, AppTheme.paddingSmall)
        .background(theme.lineNumberBackground)
    }

    private var codeTextView: some View {
        Text(highlightedCode)
            .font(.system(.body, design: .monospaced))
            .textSelection(.enabled)
            .padding(AppTheme.paddingMedium)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
