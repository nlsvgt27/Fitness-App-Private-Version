import Foundation
import Observation

@Observable
@MainActor
final class DashboardViewModel {
    var plans: [FitnessPlan] = []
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
            async let plansTask = apiClient.fetchPlans()
            async let statsTask = apiClient.fetchProgressStats()
            self.plans = try await plansTask
            self.stats = try await statsTask
        } catch {
            self.error = error
        }
    }
}
