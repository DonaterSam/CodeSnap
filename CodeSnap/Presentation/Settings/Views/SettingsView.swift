import SwiftUI
import UniformTypeIdentifiers

/// App settings screen.
struct SettingsView: View {
    @Environment(DependencyContainer.self) private var container
    @State private var viewModel: SettingsViewModel?
    @State private var showExportSheet = false
    @State private var exportedContent: String?
    @State private var showDocumentPicker = false

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    settingsContent(vm: vm)
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Settings")
        }
        .task {
            if viewModel == nil {
                viewModel = SettingsViewModel(
                    snippetUseCases: container.snippetUseCases,
                    categoryUseCases: container.categoryUseCases,
                    exportUseCases: container.exportUseCases
                )
            }
            if let vm = viewModel {
                await vm.loadStats()
            }
        }
    }

    @ViewBuilder
    private func settingsContent(vm: SettingsViewModel) -> some View {
        Form {
            // Appearance
            Section("Appearance") {
                Picker("App Appearance", selection: Binding(
                    get: { vm.appAppearance },
                    set: { vm.setAppearance($0) }
                )) {
                    ForEach(SettingsViewModel.AppAppearance.allCases) { appearance in
                        Text(appearance.displayName).tag(appearance)
                    }
                }
            }

            // Code Theme
            Section("Code Theme") {
                ForEach(CodeTheme.allThemes) { theme in
                    themeRow(theme: theme, vm: vm)
                }
            }

            // Data
            Section("Data") {
                HStack {
                    Label("Snippets", systemImage: "curlybraces")
                    Spacer()
                    Text("\(vm.snippetCount)")
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Label("Categories", systemImage: "folder")
                    Spacer()
                    Text("\(vm.categoryCount)")
                        .foregroundStyle(.secondary)
                }
            }

            // Export
            Section("Export") {
                Button {
                    Task {
                        if let content = await vm.exportAll(format: .json) {
                            exportedContent = content
                            showExportSheet = true
                        }
                    }
                } label: {
                    Label("Export All as JSON", systemImage: "square.and.arrow.up")
                }

                Button {
                    Task {
                        if let content = await vm.exportAll(format: .markdown) {
                            exportedContent = content
                            showExportSheet = true
                        }
                    }
                } label: {
                    Label("Export All as Markdown", systemImage: "doc.text")
                }
            }

            // Import
            Section("Import") {
                Button {
                    showDocumentPicker = true
                } label: {
                    Label("Import from JSON", systemImage: "square.and.arrow.down")
                }
            }

            // About
            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("Built with")
                    Spacer()
                    Text("SwiftUI + SwiftData")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .sheet(isPresented: $showExportSheet) {
            if let content = exportedContent {
                ShareSheet(items: [content])
            }
        }
        .fileImporter(
            isPresented: $showDocumentPicker,
            allowedContentTypes: [.json],
            allowsMultipleSelection: false
        ) { result in
            handleFileImport(result: result, vm: vm)
        }
        .alert(
            vm.importResultSuccess ? "Import Successful" : "Import Failed",
            isPresented: Binding(
                get: { vm.showImportResult },
                set: { vm.showImportResult = $0 }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(vm.importResultMessage)
        }
    }

    private func themeRow(theme: CodeTheme, vm: SettingsViewModel) -> some View {
        Button {
            vm.setTheme(theme)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(theme.name)
                        .font(.body)
                        .foregroundStyle(.primary)

                    // Mini preview
                    HStack(spacing: 2) {
                        Circle().fill(theme.keywordColor).frame(width: 10, height: 10)
                        Circle().fill(theme.stringColor).frame(width: 10, height: 10)
                        Circle().fill(theme.commentColor).frame(width: 10, height: 10)
                        Circle().fill(theme.numberColor).frame(width: 10, height: 10)
                        Circle().fill(theme.typeColor).frame(width: 10, height: 10)
                        Circle().fill(theme.functionColor).frame(width: 10, height: 10)
                    }
                }

                Spacer()

                if vm.selectedThemeID == theme.id {
                    Image(systemName: "checkmark")
                        .foregroundStyle(Color.accentColor)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func handleFileImport(result: Result<[URL], Error>, vm: SettingsViewModel) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            guard url.startAccessingSecurityScopedResource() else { return }
            defer { url.stopAccessingSecurityScopedResource() }

            do {
                let data = try Data(contentsOf: url)
                if let jsonString = String(data: data, encoding: .utf8) {
                    Task { await vm.importSnippets(from: jsonString) }
                }
            } catch {
                vm.importResultMessage = "Failed to read file: \(error.localizedDescription)"
                vm.importResultSuccess = false
                vm.showImportResult = true
            }

        case .failure(let error):
            vm.importResultMessage = "Failed to pick file: \(error.localizedDescription)"
            vm.importResultSuccess = false
            vm.showImportResult = true
        }
    }
}
