import Foundation
import Observation

@Observable
@MainActor
final class WorkoutViewModel {
    var workouts: [Workout] = []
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
            self.workouts = try await apiClient.fetchWorkouts()
        } catch {
            self.error = error
        }
    }

    func delete(_ workout: Workout) async {
        do {
            try await apiClient.deleteWorkout(id: workout.id)
            workouts.removeAll { $0.id == workout.id }
        } catch {
            self.error = error
        }
    }
}
