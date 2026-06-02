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

    func create(name: String, description: String, exerciseIds: [String]) async {
        do {
            let new = try await apiClient.createWorkout(
                name: name, description: description, exerciseIds: exerciseIds
            )
            workouts.insert(new, at: 0)
        } catch {
            self.error = error
        }
    }

    func update(id: String, name: String, description: String, exerciseIds: [String]) async {
        do {
            let updated = try await apiClient.updateWorkout(
                id: id, name: name, description: description, exerciseIds: exerciseIds
            )
            if let idx = workouts.firstIndex(where: { $0.id == id }) {
                workouts[idx] = updated
            }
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
