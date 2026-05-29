import SwiftUI

/// Full-featured snippet editor for create and edit operations.
struct EditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: EditorViewModel
    @FocusState private var focusedField: Field?

    enum Field {
        case title, code, tags, notes
    }

    var body: some View {
        Form {
            titleSection
            codeSection
            languageSection
            organizationSection
            notesSection
        }
        .navigationTitle(viewModel.isEditing ? "Edit Snippet" : "New Snippet")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") {
                    if viewModel.hasUnsavedChanges {
                        viewModel.showDiscardAlert = true
                    } else {
                        dismiss()
                    }
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button(viewModel.isEditing ? "Save" : "Create") {
                    Task {
                        if await viewModel.save() {
                            dismiss()
                        }
                    }
                }
                .fontWeight(.semibold)
                .disabled(viewModel.isSaving)
            }

            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    focusedField = nil
                }
            }
        }
        .alert("Validation Error", isPresented: $viewModel.showValidationError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.validationMessage)
        }
        .alert("Discard Changes?", isPresented: $viewModel.showDiscardAlert) {
            Button("Discard", role: .destructive) {
                dismiss()
            }
            Button("Keep Editing", role: .cancel) {}
        } message: {
            Text("You have unsaved changes. Are you sure you want to discard them?")
        }
        .task {
            await viewModel.loadCategories()
        }
    }

    // MARK: - Sections

    private var titleSection: some View {
        Section {
            TextField("Snippet Title", text: $viewModel.title)
                .font(.headline)
                .focused($focusedField, equals: .title)
        } header: {
            Text("Title")
        }
    }

    private var codeSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                CodeEditorView(
                    code: $viewModel.code,
                    language: viewModel.language,
                    onCodeChanged: {
                        viewModel.updatePreview()
                    }
                )
                .frame(minHeight: 200)
                .focused($focusedField, equals: .code)

                HStack {
                    Button {
                        viewModel.autoDetectLanguage()
                    } label: {
                        Label("Auto-Detect Language", systemImage: "wand.and.stars")
                            .font(.caption)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Spacer()

                    Text("\(viewModel.code.components(separatedBy: "\n").count) lines")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        } header: {
            Text("Code")
        }
    }

    private var languageSection: some View {
        Section {
            Picker("Language", selection: $viewModel.language) {
                ForEach(ProgrammingLanguage.allCases) { lang in
                    Label(lang.displayName, systemImage: lang.iconName)
                        .tag(lang)
                }
            }
        } header: {
            Text("Language")
        }
    }

    private var organizationSection: some View {
        Section {
            if !viewModel.categories.isEmpty {
                Picker("Category", selection: $viewModel.selectedCategoryID) {
                    Text("None").tag(UUID?.none)
                    ForEach(viewModel.categories) { cat in
                        Label(cat.name, systemImage: cat.iconName)
                            .tag(UUID?.some(cat.id))
                    }
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                TextField("Tags (comma separated)", text: $viewModel.tagsText)
                    .focused($focusedField, equals: .tags)

                if !viewModel.parsedTags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(viewModel.parsedTags, id: \.self) { tag in
                                Text("#\(tag)")
                                    .font(.caption)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.accentColor.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }

            Toggle("Favorite", isOn: $viewModel.isFavorite)
        } header: {
            Text("Organization")
        }
    }

    private var notesSection: some View {
        Section {
            TextEditor(text: $viewModel.notes)
                .frame(minHeight: 80)
                .font(.subheadline)
                .focused($focusedField, equals: .notes)
        } header: {
            Text("Notes")
        }
    }
}
