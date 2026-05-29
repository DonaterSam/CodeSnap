import SwiftUI

/// Row view for snippet list display.
struct SnippetRowView: View {
    let snippet: Snippet
    let category: Category?
    let codeTheme: CodeTheme
    let highlighter: SyntaxHighlighter

    @State private var highlightedPreview: AttributedString?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(snippet.title)
                            .font(.headline)
                            .lineLimit(1)
                        if snippet.isFavorite {
                            Image(systemName: "star.fill")
                                .font(.caption)
                                .foregroundStyle(.yellow)
                        }
                    }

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

                        Text(snippet.updatedAt.shortDisplayString)
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }

            // Code preview
            if let highlighted = highlightedPreview {
                Text(highlighted)
                    .font(.system(.caption, design: .monospaced))
                    .lineLimit(3)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(codeTheme.backgroundColor.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            }

            // Tags
            if !snippet.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(snippet.tags.prefix(5), id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color(.tertiarySystemFill))
                                .clipShape(Capsule())
                        }
                        if snippet.tags.count > 5 {
                            Text("+\(snippet.tags.count - 5)")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
        .task {
            highlightedPreview = highlighter.highlight(
                code: snippet.codePreview(maxLines: 3),
                language: snippet.language,
                theme: codeTheme
            )
        }
    }
}
