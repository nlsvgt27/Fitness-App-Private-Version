import Foundation

enum StorageKey: String {
    case apiBaseURL = "fitness.api.baseURL"
    case apiKey = "fitness.api.key"
    case useMockAPI = "fitness.api.useMock"
    case notificationPermissionRequested = "fitness.notifications.permissionRequested"
}

final class LocalStorage {
    static let shared = LocalStorage()
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func string(for key: StorageKey) -> String? {
        defaults.string(forKey: key.rawValue)
    }

    func setString(_ value: String?, for key: StorageKey) {
        defaults.set(value, forKey: key.rawValue)
    }

    func bool(for key: StorageKey) -> Bool {
        defaults.bool(forKey: key.rawValue)
    }

    func setBool(_ value: Bool, for key: StorageKey) {
        defaults.set(value, forKey: key.rawValue)
    }
}
