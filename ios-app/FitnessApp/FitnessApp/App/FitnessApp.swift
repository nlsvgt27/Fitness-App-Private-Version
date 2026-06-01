import SwiftUI

@main
struct FitnessAppApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Dashboard", systemImage: "house.fill") }

            PlanListView()
                .tabItem { Label("Pläne", systemImage: "list.bullet") }

            WorkoutListView()
                .tabItem { Label("Training", systemImage: "figure.strengthtraining.traditional") }

            ProgressTabView()
                .tabItem { Label("Fortschritt", systemImage: "chart.line.uptrend.xyaxis") }

            SettingsView()
                .tabItem { Label("Einstellungen", systemImage: "gear") }
        }
    }
}

#Preview {
    ContentView()
}
