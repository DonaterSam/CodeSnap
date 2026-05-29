import SwiftUI

/// Screen for managing snippet categories.
struct CategoriesView: View {
    @Environment(DependencyContainer.self) private var container
    @State private var viewModel: CategoriesViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    categoriesContent(vm: vm)
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Categories")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel?.prepareAdd()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: Binding(
                get: { viewModel?.showingAddSheet ?? false },
                set: { viewModel?.showingAddSheet = $0 }
            )) {
                if let vm = viewModel {
                    categoryFormSheet(vm: vm, title: "New Category")
                }
            }
            .sheet(isPresented: Binding(
                get: { viewModel?.showingEditSheet ?? false },
                set: { viewModel?.showingEditSheet = $0 }
            )) {
                if let vm = viewModel {
                    categoryFormSheet(vm: vm, title: "Edit Category")
                }
            }
            .alert("Delete Category?", isPresented: Binding(
                get: { viewModel?.showingDeleteConfirmation ?? false },
                set: { viewModel?.showingDeleteConfirmation = $0 }
            )) {
                Button("Delete", role: .destructive) {
                    if let vm = viewModel {
                        Task { await vm.deleteCategory() }
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will remove the category. Snippets in this category will become uncategorized.")
            }
        }
        .task {
            if viewModel == nil {
                viewModel = CategoriesViewModel(
                    categoryUseCases: container.categoryUseCases,
                    snippetUseCases: container.snippetUseCases
                )
            }
            if let vm = viewModel {
                await vm.loadCategories()
            }
        }
    }

    @ViewBuilder
    private func categoriesContent(vm: CategoriesViewModel) -> some View {
        if vm.categories.isEmpty && !vm.isLoading {
            EmptyStateView(
                icon: "folder",
                title: "No Categories",
                message: "Create categories to organize your snippets.",
                actionTitle: "New Category",
                action: { vm.prepareAdd() }
            )
        } else {
            List {
                ForEach(vm.categories) { category in
                    CategoryRow(
                        category: category,
                        snippetCount: vm.snippetCounts[category.id] ?? 0
                    )
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            vm.confirmDelete(category)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }

                        Button {
                            vm.prepareEdit(category)
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.orange)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .refreshable {
                await vm.loadCategories()
            }
        }
    }

    private func categoryFormSheet(vm: CategoriesViewModel, title: String) -> some View {
        NavigationStack {
            CategoryFormView(
                name: Binding(get: { vm.formName }, set: { vm.formName = $0 }),
                colorHex: Binding(get: { vm.formColorHex }, set: { vm.formColorHex = $0 }),
                iconName: Binding(get: { vm.formIconName }, set: { vm.formIconName = $0 })
            )
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        vm.showingAddSheet = false
                        vm.showingEditSheet = false
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        Task { await vm.saveCategory() }
                    }
                    .fontWeight(.semibold)
                    .disabled(vm.formName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - Category Row

struct CategoryRow: View {
    let category: Category
    let snippetCount: Int

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: category.iconName)
                .font(.title3)
                .foregroundStyle(Color(hex: category.colorHex))
                .frame(width: 36, height: 36)
                .background(Color(hex: category.colorHex).opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(category.name)
                    .font(.body)
                    .fontWeight(.medium)

                Text("\(snippetCount) snippet\(snippetCount == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Category Form

struct CategoryFormView: View {
    @Binding var name: String
    @Binding var colorHex: String
    @Binding var iconName: String

    var body: some View {
        Form {
            Section("Name") {
                TextField("Category Name", text: $name)
            }

            Section("Color") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 12) {
                    ForEach(AppTheme.categoryColors, id: \.self) { hex in
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: 36, height: 36)
                            .overlay(
                                Circle()
                                    .stroke(Color.primary, lineWidth: hex == colorHex ? 2.5 : 0)
                                    .padding(-2)
                            )
                            .onTapGesture {
                                colorHex = hex
                            }
                    }
                }
                .padding(.vertical, 4)
            }

            Section("Icon") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 12) {
                    ForEach(AppTheme.categoryIcons, id: \.self) { icon in
                        Image(systemName: icon)
                            .font(.title3)
                            .frame(width: 40, height: 40)
                            .background(icon == iconName ? Color.accentColor.opacity(0.2) : Color(.tertiarySystemFill))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(icon == iconName ? Color.accentColor : Color.clear, lineWidth: 2)
                            )
                            .onTapGesture {
                                iconName = icon
                            }
                    }
                }
                .padding(.vertical, 4)
            }

            Section("Preview") {
                CategoryRow(
                    category: Category(
                        name: name.isEmpty ? "Category Name" : name,
                        colorHex: colorHex,
                        iconName: iconName
                    ),
                    snippetCount: 0
                )
            }
        }
    }
}
