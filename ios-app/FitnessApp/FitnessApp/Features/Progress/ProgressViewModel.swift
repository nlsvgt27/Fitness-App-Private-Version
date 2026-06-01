import Foundation
import Observation

@Observable
@MainActor
final class ProgressTabViewModel {
    var entries: [ProgressEntry] = []
    var stats: ProgressStats?
    var isLoading = false
    var error: Error?

    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol = AppEnvironment.shared.apiClient) {
        self.apiClient = apiClient
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            async let entriesTask = apiClient.fetchProgress(workoutId: nil, limit: 30)
            async let statsTask = apiClient.fetchProgressStats()
            self.entries = try await entriesTask
            self.stats = try await statsTask
        } catch {
            self.error = error
        }
    }
}
