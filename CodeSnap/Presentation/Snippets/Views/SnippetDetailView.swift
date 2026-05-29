import SwiftUI

/// Detail view showing a full snippet with syntax-highlighted code.
struct SnippetDetailView: View {
    @Environment(DependencyContainer.self) private var container
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: SnippetDetailViewModel?
    @State private var showingEditor = false

    let snippet: Snippet

    private var codeTheme: CodeTheme {
        let themeID = UserDefaults.standard.string(forKey: AppConstants.Settings.codeTheme) ?? "xcode"
        return CodeTheme.allThemes.first { $0.id == themeID } ?? .xcode
    }

    var body: some View {
        Group {
            if let vm = viewModel {
                detailContent(vm: vm)
            } else {
                ProgressView()
            }
        }
        .navigationTitle(snippet.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let vm = viewModel {
                toolbarContent(vm: vm)
            }
        }
        .sheet(isPresented: $showingEditor) {
            NavigationStack {
                EditorView(viewModel: EditorViewModel(
                    snippet: viewModel?.snippet ?? snippet,
                    snippetUseCases: container.snippetUseCases,
                    categoryUseCases: container.categoryUseCases,
                    codeTheme: codeTheme
                ))
            }
            .onDisappear {
                // Refresh the snippet after editing
                Task {
                    if let updated = try? await container.snippetUseCases.getSnippet(id: snippet.id) {
                        viewModel?.snippet = updated
                        viewModel?.highlightCode()
                    }
                }
            }
        }
        .sheet(isPresented: Binding(
            get: { viewModel?.showShareSheet ?? false },
            set: { viewModel?.showShareSheet = $0 }
        )) {
            if let content = viewModel?.exportedContent {
                ShareSheet(items: [content])
            }
        }
        .task {
            if viewModel == nil {
                let vm = SnippetDetailViewModel(
                    snippet: snippet,
                    snippetUseCases: container.snippetUseCases,
                    exportUseCases: container.exportUseCases,
                    codeTheme: codeTheme
                )
                viewModel = vm
                vm.highlightCode()
            }
        }
    }

    @ViewBuilder
    private func detailContent(vm: SnippetDetailViewModel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Metadata section
                metadataSection(vm: vm)

                // Code section
                codeSection(vm: vm)

                // Notes section
                if !vm.snippet.notes.isEmpty {
                    notesSection(vm: vm)
                }

                // Tags section
                if !vm.snippet.tags.isEmpty {
                    tagsSection(vm: vm)
                }

                // Info section
                infoSection(vm: vm)
            }
            .padding()
        }
    }

    private func metadataSection(vm: SnippetDetailViewModel) -> some View {
        HStack(spacing: 12) {
            LanguageBadge(language: vm.snippet.language)

            if vm.snippet.isFavorite {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundStyle(.yellow)
                    Text("Favorite")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text("\(vm.snippet.code.components(separatedBy: "\n").count) lines")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func codeSection(vm: SnippetDetailViewModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Code")
                    .font(.headline)

                Spacer()

                Button {
                    vm.copyToClipboard()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: vm.showCopyConfirmation ? "checkmark" : "doc.on.doc")
                        Text(vm.showCopyConfirmation ? "Copied!" : "Copy")
                            .font(.caption)
                    }
                    .foregroundStyle(vm.showCopyConfirmation ? Color.green : Color.accentColor)
                    .animation(.easeInOut, value: vm.showCopyConfirmation)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            SyntaxHighlightedCodeView(
                code: vm.snippet.code,
                language: vm.snippet.language,
                theme: codeTheme
            )
        }
    }

    private func notesSection(vm: SnippetDetailViewModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes")
                .font(.headline)

            Text(vm.snippet.notes)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.tertiarySystemFill))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    private func tagsSection(vm: SnippetDetailViewModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Tags")
                .font(.headline)

            TagsView(tags: vm.snippet.tags)
        }
    }

    private func infoSection(vm: SnippetDetailViewModel) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Divider()
                .padding(.vertical, 4)

            HStack {
                Text("Created")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(vm.snippet.createdAt.displayString)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack {
                Text("Modified")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(vm.snippet.updatedAt.displayString)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ToolbarContentBuilder
    private func toolbarContent(vm: SnippetDetailViewModel) -> some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            Menu {
                Button {
                    vm.exportSnippet(format: .plainText)
                } label: {
                    Label("Share as Plain Text", systemImage: "doc.plaintext")
                }

                Button {
                    vm.exportSnippet(format: .markdown)
                } label: {
                    Label("Share as Markdown", systemImage: "text.badge.checkmark")
                }

                Button {
                    vm.exportSnippet(format: .json)
                } label: {
                    Label("Share as JSON", systemImage: "curlybraces")
                }
            } label: {
                Image(systemName: "square.and.arrow.up")
            }

            Button {
                Task { await vm.toggleFavorite() }
            } label: {
                Image(systemName: vm.snippet.isFavorite ? "star.fill" : "star")
                    .foregroundStyle(vm.snippet.isFavorite ? Color.yellow : Color.accentColor)
            }

            Button {
                showingEditor = true
            } label: {
                Image(systemName: "pencil")
            }
        }
    }
}
