import SwiftUI

/// A small badge displaying a programming language icon and name.
struct LanguageBadge: View {
    let language: ProgrammingLanguage

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: language.iconName)
                .font(.caption2)
            Text(language.displayName)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
    }
}

#Preview {
    HStack {
        LanguageBadge(language: .swift)
        LanguageBadge(language: .python)
        LanguageBadge(language: .javascript)
    }
    .padding()
}
