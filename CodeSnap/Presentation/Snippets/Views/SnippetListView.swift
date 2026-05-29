import SwiftUI

/// Main snippet list screen with search, filters, and list/grid toggle.
struct SnippetListView: View {
    @Environment(DependencyContainer.self) private var container
    @State private var viewModel: SnippetListViewModel?
    @State private var showingEditor = false
    @State private var selectedSnippet: Snippet?
    @State private var showFilterSheet = false

    private var codeTheme: CodeTheme {
        let themeID = UserDefaults.standard.string(forKey: AppConstants.Settings.codeTheme) ?? "xcode"
        return CodeTheme.allThemes.first { $0.id == themeID } ?? .xcode
    }

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    mainContent(vm: vm)
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Snippets")
            .toolbar {
                toolbarContent
            }
            .sheet(isPresented: $showingEditor) {
                if let vm = viewModel {
                    editorSheet(vm: vm)
                }
            }
            .sheet(isPresented: $showFilterSheet) {
                if let vm = viewModel {
                    FilterSheetView(filter: Binding(
                        get: { vm.filter },
                        set: { vm.filter = $0 }
                    ), categories: vm.categories) {
                        Task { await vm.loadSnippets() }
                    }
                }
            }
        }
        .task {
            if viewModel == nil {
                let vm = SnippetListViewModel(
                    snippetUseCases: container.snippetUseCases,
                    categoryUseCases: container.categoryUseCases
                )
                viewModel = vm
            }
            if let vm = viewModel {
                await vm.loadCategories()
                await vm.loadSnippets()
            }
        }
    }

    @ViewBuilder
    private func mainContent(vm: SnippetListViewModel) -> some View {
        if vm.snippets.isEmpty && !vm.isLoading {
            if vm.filter.isActive {
                EmptyStateView(
                    icon: "magnifyingglass",
                    title: "No Results",
                    message: "Try adjusting your search or filters.",
                    actionTitle: "Clear Filters",
                    action: {
                        vm.clearFilters()
                        Task { await vm.loadSnippets() }
                    }
                )
            } else {
                EmptyStateView(
                    icon: "curlybraces",
                    title: "No Snippets Yet",
                    message: "Tap + to create your first code snippet.",
                    actionTitle: "New Snippet",
                    action: { showingEditor = true }
                )
            }
        } else {
            snippetContent(vm: vm)
        }
    }

    @ViewBuilder
    private func snippetContent(vm: SnippetListViewModel) -> some View {
        VStack(spacing: 0) {
            searchBar(vm: vm)

            if vm.filter.isActive {
                activeFiltersBar(vm: vm)
            }

            if vm.isGridView {
                gridView(vm: vm)
            } else {
                listView(vm: vm)
            }
        }
    }

    private func searchBar(vm: SnippetListViewModel) -> some View {
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search snippets...", text: Binding(
                    get: { vm.filter.searchText },
                    set: { newValue in
                        vm.filter.searchText = newValue
                        Task { await vm.loadSnippets() }
                    }
                ))
                .textFieldStyle(.plain)

                if !vm.filter.searchText.isEmpty {
                    Button {
                        vm.filter.searchText = ""
                        Task { await vm.loadSnippets() }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(10)
            .background(Color(.tertiarySystemFill))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    private func activeFiltersBar(vm: SnippetListViewModel) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if let lang = vm.filter.language {
                    filterChip(label: lang.displayName) {
                        vm.filter.language = nil
                        Task { await vm.loadSnippets() }
                    }
                }
                if vm.filter.favoritesOnly {
                    filterChip(label: "Favorites") {
                        vm.filter.favoritesOnly = false
                        Task { await vm.loadSnippets() }
                    }
                }
                if let catID = vm.filter.categoryID,
                   let cat = vm.categories.first(where: { $0.id == catID }) {
                    filterChip(label: cat.name) {
                        vm.filter.categoryID = nil
                        Task { await vm.loadSnippets() }
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.bottom, 4)
    }

    private func filterChip(label: String, onRemove: @escaping () -> Void) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.caption)
                .fontWeight(.medium)
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption2)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.accentColor.opacity(0.15))
        .foregroundStyle(Color.accentColor)
        .clipShape(Capsule())
    }

    private func listView(vm: SnippetListViewModel) -> some View {
        List {
            ForEach(vm.snippets) { snippet in
                NavigationLink(value: snippet) {
                    SnippetRowView(
                        snippet: snippet,
                        category: vm.category(for: snippet),
                        codeTheme: codeTheme,
                        highlighter: container.syntaxHighlighter
                    )
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        Task { await vm.deleteSnippet(snippet) }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .leading) {
                    Button {
                        Task { await vm.toggleFavorite(snippet) }
                    } label: {
                        Label(
                            snippet.isFavorite ? "Unfavorite" : "Favorite",
                            systemImage: snippet.isFavorite ? "star.slash" : "star.fill"
                        )
                    }
                    .tint(.yellow)
                }
            }
        }
        .listStyle(.plain)
        .refreshable {
            await vm.loadSnippets()
        }
        .navigationDestination(for: Snippet.self) { snippet in
            SnippetDetailView(snippet: snippet)
        }
    }

    private func gridView(vm: SnippetListViewModel) -> some View {
        ScrollView {
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 300), spacing: 16)],
                spacing: 16
            ) {
                ForEach(vm.snippets) { snippet in
                    NavigationLink(value: snippet) {
                        SnippetCardView(
                            snippet: snippet,
                            category: vm.category(for: snippet),
                            codeTheme: codeTheme,
                            highlighter: container.syntaxHighlighter
                        )
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        snippetContextMenu(snippet: snippet, vm: vm)
                    }
                }
            }
            .padding()
        }
        .navigationDestination(for: Snippet.self) { snippet in
            SnippetDetailView(snippet: snippet)
        }
    }

    @ViewBuilder
    private func snippetContextMenu(snippet: Snippet, vm: SnippetListViewModel) -> some View {
        Button {
            Task { await vm.toggleFavorite(snippet) }
        } label: {
            Label(
                snippet.isFavorite ? "Remove from Favorites" : "Add to Favorites",
                systemImage: snippet.isFavorite ? "star.slash" : "star"
            )
        }

        Button {
            UIPasteboard.general.string = snippet.code
        } label: {
            Label("Copy Code", systemImage: "doc.on.doc")
        }

        Divider()

        Button(role: .destructive) {
            Task { await vm.deleteSnippet(snippet) }
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            if let vm = viewModel {
                Button {
                    vm.toggleViewMode()
                } label: {
                    Image(systemName: vm.isGridView ? "list.bullet" : "square.grid.2x2")
                }
            }
        }

        ToolbarItemGroup(placement: .topBarTrailing) {
            Button {
                showFilterSheet = true
            } label: {
                Image(systemName: viewModel?.filter.isActive == true ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
            }

            Button {
                showingEditor = true
            } label: {
                Image(systemName: "plus")
            }
        }
    }

    private func editorSheet(vm: SnippetListViewModel) -> some View {
        NavigationStack {
            EditorView(viewModel: EditorViewModel(
                snippetUseCases: container.snippetUseCases,
                categoryUseCases: container.categoryUseCases,
                codeTheme: codeTheme
            ))
        }
        .onDisappear {
            Task { await vm.loadSnippets() }
        }
    }
}

// MARK: - Filter Sheet

struct FilterSheetView: View {
    @Binding var filter: SnippetFilter
    let categories: [Category]
    let onApply: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Language") {
                    Picker("Language", selection: $filter.language) {
                        Text("All Languages").tag(ProgrammingLanguage?.none)
                        ForEach(ProgrammingLanguage.allCases.filter { $0 != .plain }) { lang in
                            Label(lang.displayName, systemImage: lang.iconName)
                                .tag(ProgrammingLanguage?.some(lang))
                        }
                    }
                }

                if !categories.isEmpty {
                    Section("Category") {
                        Picker("Category", selection: $filter.categoryID) {
                            Text("All Categories").tag(UUID?.none)
                            ForEach(categories) { cat in
                                Label(cat.name, systemImage: cat.iconName)
                                    .tag(UUID?.some(cat.id))
                            }
                        }
                    }
                }

                Section("Filter") {
                    Toggle("Favorites Only", isOn: $filter.favoritesOnly)
                }

                Section("Sort By") {
                    Picker("Sort", selection: $filter.sortOrder) {
                        ForEach(SnippetFilter.SortOrder.allCases) { order in
                            Text(order.displayName).tag(order)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Reset") {
                        filter = SnippetFilter()
                        onApply()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Apply") {
                        onApply()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
