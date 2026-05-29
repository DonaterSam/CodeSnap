import SwiftUI

/// Grid card view for snippet display.
struct SnippetCardView: View {
    let snippet: Snippet
    let category: Category?
    let codeTheme: CodeTheme
    let highlighter: SyntaxHighlighter

    @State private var highlightedPreview: AttributedString?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                Text(snippet.title)
                    .font(.headline)
                    .lineLimit(1)

                Spacer()

                if snippet.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundStyle(.yellow)
                }
            }

            // Language & Category
            HStack(spacing: 8) {
                LanguageBadge(language: snippet.language)

                if let category {
                    HStack(spacing: 3) {
                        Image(systemName: category.iconName)
                            .font(.caption2)
                            .foregroundStyle(Color(hex: category.colorHex))
                        Text(category.name)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()
            }

            // Code preview
            if let highlighted = highlightedPreview {
                Text(highlighted)
                    .font(.system(.caption, design: .monospaced))
                    .lineLimit(6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
                    .background(codeTheme.backgroundColor)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            // Footer
            HStack {
                if !snippet.tags.isEmpty {
                    Text(snippet.tags.prefix(3).map { "#\($0)" }.joined(separator: " "))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Text(snippet.updatedAt.shortDisplayString)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(12)
        .cardStyle()
        .task {
            highlightedPreview = highlighter.highlight(
                code: snippet.codePreview(maxLines: 6),
                language: snippet.language,
                theme: codeTheme
            )
        }
    }
}
