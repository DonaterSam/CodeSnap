import UIKit
import Social
import UniformTypeIdentifiers
import SwiftUI
import SwiftData

/// Share Extension view controller that accepts text from other apps
/// and creates a new snippet.
class ShareViewController: UIViewController {
    private var sharedText: String = ""

    override func viewDidLoad() {
        super.viewDidLoad()
        extractSharedText()
    }

    private func extractSharedText() {
        guard let extensionItems = extensionContext?.inputItems as? [NSExtensionItem] else {
            closeExtension()
            return
        }

        for item in extensionItems {
            guard let attachments = item.attachments else { continue }
            for provider in attachments {
                if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
                    provider.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) { [weak self] data, error in
                        guard let self, error == nil else { return }
                        if let text = data as? String {
                            DispatchQueue.main.async {
                                self.sharedText = text
                                self.presentShareUI()
                            }
                        }
                    }
                    return
                }
            }
        }

        closeExtension()
    }

    private func presentShareUI() {
        let hostingController = UIHostingController(rootView: ShareExtensionView(
            sharedText: sharedText,
            onSave: { [weak self] title, language in
                self?.saveSnippet(title: title, code: self?.sharedText ?? "", language: language)
            },
            onCancel: { [weak self] in
                self?.closeExtension()
            }
        ))

        addChild(hostingController)
        view.addSubview(hostingController.view)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        hostingController.didMove(toParent: self)
    }

    private func saveSnippet(title: String, code: String, language: String) {
        // Save directly to SwiftData
        do {
            let schema = Schema([SDSnippetShare.self])
            let config = ModelConfiguration("CodeSnap", schema: schema)
            let container = try ModelContainer(for: schema, configurations: config)
            let context = ModelContext(container)

            let snippet = SDSnippetShare(
                title: title,
                code: code,
                languageRaw: language
            )
            context.insert(snippet)
            try context.save()
        } catch {
            // If save fails, the user can still create it in the main app
        }

        closeExtension()
    }

    private func closeExtension() {
        extensionContext?.completeRequest(returningItems: nil)
    }
}

// MARK: - SwiftData model for Share Extension (simplified mirror of SDSnippet)

@Model
final class SDSnippetShare {
    @Attribute(.unique) var id: UUID
    var title: String
    var code: String
    var languageRaw: String
    var tagsRaw: String
    var categoryID: UUID?
    var notes: String
    var isFavorite: Bool
    var createdAt: Date
    var updatedAt: Date

    init(
        title: String = "",
        code: String = "",
        languageRaw: String = "plain"
    ) {
        self.id = UUID()
        self.title = title
        self.code = code
        self.languageRaw = languageRaw
        self.tagsRaw = ""
        self.categoryID = nil
        self.notes = ""
        self.isFavorite = false
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Share Extension SwiftUI View

struct ShareExtensionView: View {
    let sharedText: String
    let onSave: (String, String) -> Void
    let onCancel: () -> Void

    @State private var title = ""
    @State private var selectedLanguage = "plain"

    private let languages = [
        ("plain", "Plain Text"),
        ("swift", "Swift"),
        ("python", "Python"),
        ("javascript", "JavaScript"),
        ("go", "Go"),
        ("html", "HTML"),
        ("css", "CSS"),
        ("json", "JSON"),
        ("sql", "SQL")
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("Snippet Title", text: $title)
                }

                Section("Language") {
                    Picker("Language", selection: $selectedLanguage) {
                        ForEach(languages, id: \.0) { lang in
                            Text(lang.1).tag(lang.0)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Preview") {
                    Text(String(sharedText.prefix(500)))
                        .font(.system(.caption, design: .monospaced))
                        .lineLimit(10)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Save to CodeSnap")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel", action: onCancel)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let snippetTitle = title.isEmpty ? "Shared Snippet" : title
                        onSave(snippetTitle, selectedLanguage)
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            autoDetectLanguage()
        }
    }

    private func autoDetectLanguage() {
        // Simple keyword-based detection for the share extension
        let code = sharedText.lowercased()
        if code.contains("func ") && (code.contains("import ") || code.contains("var ") || code.contains("let ")) {
            selectedLanguage = "swift"
        } else if code.contains("def ") && code.contains("import ") {
            selectedLanguage = "python"
        } else if code.contains("function ") || code.contains("const ") || code.contains("=>") {
            selectedLanguage = "javascript"
        } else if code.contains("package ") && code.contains("func ") {
            selectedLanguage = "go"
        } else if code.contains("<html") || code.contains("<div") {
            selectedLanguage = "html"
        } else if code.contains("select ") && code.contains("from ") {
            selectedLanguage = "sql"
        } else if code.hasPrefix("{") || code.hasPrefix("[") {
            selectedLanguage = "json"
        }
    }
}
