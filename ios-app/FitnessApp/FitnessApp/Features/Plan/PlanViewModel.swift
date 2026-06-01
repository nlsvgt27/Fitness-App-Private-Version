import Foundation
import Observation

@Observable
@MainActor
final class PlanViewModel {
    var plans: [FitnessPlan] = []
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
            self.plans = try await apiClient.fetchPlans()
        } catch {
            self.error = error
        }
    }

    func createPlan(name: String, goal: TrainingGoal, daysPerWeek: Int) async {
        do {
            let plan = try await apiClient.createPlan(
                name: name, goal: goal, daysPerWeek: daysPerWeek, workoutIds: []
            )
            plans.append(plan)
        } catch {
            self.error = error
        }
    }

    func deletePlan(_ plan: FitnessPlan) async {
        do {
            try await apiClient.deletePlan(id: plan.id)
            plans.removeAll { $0.id == plan.id }
        } catch {
            self.error = error
        }
    }
}
