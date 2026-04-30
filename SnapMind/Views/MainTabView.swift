import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem { Label("Home", systemImage: SnapMindGlyph.tabHome) }
                .tag(0)

            ImportView()
                .tabItem { Label("Import", systemImage: SnapMindGlyph.tabImport) }
                .tag(1)

            AllScreenshotsView()
                .tabItem { Label("Library", systemImage: SnapMindGlyph.tabLibrary) }
                .tag(2)

            ReviewQueueView()
                .tabItem { Label("Review", systemImage: SnapMindGlyph.tabReview) }
                .tag(3)

            SettingsView()
                .tabItem { Label("Settings", systemImage: SnapMindGlyph.tabSettings) }
                .tag(4)
        }
        .tint(SnapMindStyle.royalBlue)
        .toolbarBackground(.regularMaterial, for: .tabBar)
    }
}
