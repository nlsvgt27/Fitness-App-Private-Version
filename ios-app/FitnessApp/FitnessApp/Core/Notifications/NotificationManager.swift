import Foundation
import UIKit
import UserNotifications

@MainActor
final class NotificationManager: NSObject {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
        super.init()
    }

    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            if granted {
                UIApplication.shared.registerForRemoteNotifications()
            }
            LocalStorage.shared.setBool(true, for: .notificationPermissionRequested)
            return granted
        } catch {
            return false
        }
    }

    func sendDeviceToken(_ token: Data) async {
        let tokenString = token.map { String(format: "%02.2hhx", $0) }.joined()
        do {
            try await apiClient.registerDeviceToken(tokenString)
        } catch {
            // Im Standalone-Modus (Mock) wird das nie fehlschlagen.
            // Live-Fehler werden geloggt, aber dem User nicht gezeigt (Hintergrund-Operation).
            print("Device-Token-Registrierung fehlgeschlagen: \(error)")
        }
    }
}
