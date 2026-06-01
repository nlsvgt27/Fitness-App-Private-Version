import Foundation

/// Zentrale Dependency-Verwaltung (DI Container).
@MainActor
final class AppEnvironment {
    static let shared = AppEnvironment()

    let apiClient: APIClientProtocol
    let notificationManager: NotificationManager
    let isUsingMockAPI: Bool

    private init() {
        let storage = LocalStorage.shared
        let envWantsMock = ProcessInfo.processInfo.environment["USE_MOCK_API"] == "1"
        let storedMock = storage.bool(for: .useMockAPI)

        // Default: Mock im DEBUG, ausser explizit deaktiviert.
        #if DEBUG
        let defaultMock = true
        #else
        let defaultMock = false
        #endif

        let useMock = envWantsMock || storedMock || (defaultMock && storage.string(for: .apiBaseURL) == nil)
        self.isUsingMockAPI = useMock

        if useMock {
            self.apiClient = MockAPIClient()
        } else {
            let baseURLString = storage.string(for: .apiBaseURL) ?? "http://localhost:8000"
            let apiKey = storage.string(for: .apiKey) ?? "dev-key-change-me"
            guard let baseURL = URL(string: baseURLString) else {
                self.apiClient = MockAPIClient()
                self.notificationManager = NotificationManager(apiClient: MockAPIClient())
                return
            }
            self.apiClient = LiveAPIClient(baseURL: baseURL, apiKey: apiKey)
        }

        self.notificationManager = NotificationManager(apiClient: self.apiClient)
    }
}
