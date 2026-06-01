import Foundation
import Observation

@Observable
@MainActor
final class SettingsViewModel {
    var apiBaseURL: String
    var apiKey: String
    var useMockAPI: Bool
    var notificationsRequested: Bool

    private let storage = LocalStorage.shared

    init() {
        self.apiBaseURL = storage.string(for: .apiBaseURL) ?? "http://localhost:8000"
        self.apiKey = storage.string(for: .apiKey) ?? "dev-key-change-me"
        self.useMockAPI = storage.bool(for: .useMockAPI)
        self.notificationsRequested = storage.bool(for: .notificationPermissionRequested)
    }

    func save() {
        storage.setString(apiBaseURL, for: .apiBaseURL)
        storage.setString(apiKey, for: .apiKey)
        storage.setBool(useMockAPI, for: .useMockAPI)
    }

    func requestNotificationsPermission() async {
        _ = await AppEnvironment.shared.notificationManager.requestPermission()
        notificationsRequested = true
    }
}
