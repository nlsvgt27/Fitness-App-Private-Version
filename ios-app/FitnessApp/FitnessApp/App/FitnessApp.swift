import SwiftUI

@main
struct FitnessAppApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            AppThemeRoot {
                MainTabView()
            }
        }
    }
}
