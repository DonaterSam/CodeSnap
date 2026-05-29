import SwiftUI
import SwiftData

@main
struct CodeSnapApp: App {
    @State private var container: DependencyContainer

    init() {
        let schema = Schema([SDSnippet.self, SDCategory.self])
        let config = ModelConfiguration("CodeSnap", schema: schema)
        let modelContainer = try! ModelContainer(for: schema, configurations: config)
        _container = State(initialValue: DependencyContainer(modelContainer: modelContainer))
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(container)
                .preferredColorScheme(currentColorScheme)
        }
    }

    private var currentColorScheme: ColorScheme? {
        let raw = UserDefaults.standard.string(forKey: AppConstants.Settings.appAppearance) ?? "system"
        return SettingsViewModel.AppAppearance(rawValue: raw)?.colorScheme
    }
}
