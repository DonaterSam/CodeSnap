import SwiftUI

/// Root tab-based navigation.
struct ContentView: View {
    @State private var selectedTab: Tab = .snippets

    enum Tab: String {
        case snippets
        case categories
        case settings
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            SnippetListView()
                .tabItem {
                    Label("Snippets", systemImage: "curlybraces")
                }
                .tag(Tab.snippets)

            CategoriesView()
                .tabItem {
                    Label("Categories", systemImage: "folder")
                }
                .tag(Tab.categories)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(Tab.settings)
        }
    }
}

#Preview {
    ContentView()
        .environment(DependencyContainer.preview)
}
