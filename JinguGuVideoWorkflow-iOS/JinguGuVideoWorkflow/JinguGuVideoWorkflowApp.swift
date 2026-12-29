
import SwiftUI

@main
@MainActor
struct JinguGuVideoWorkflowApp: App {
    @StateObject private var settings = AppSettings()
    @StateObject private var scripts = ScriptStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(settings)
                .environmentObject(scripts)
                .preferredColorScheme(.light)
                .tint(BrandStyle.gold)
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            CreateScriptView()
                .tabItem {
                    Label("创作", systemImage: "sparkles.rectangle.stack")
                }

            HistoryView()
                .tabItem {
                    Label("脚本库", systemImage: "doc.text.magnifyingglass")
                }

            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "slider.horizontal.3")
                }
        }
    }
}
