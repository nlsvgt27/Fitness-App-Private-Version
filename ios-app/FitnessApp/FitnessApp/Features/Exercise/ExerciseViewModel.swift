import Foundation
import Observation

@Observable
@MainActor
final class ExerciseViewModel {
    var exercises: [Exercise] = []
    var filter: MuscleGroup?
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
            self.exercises = try await apiClient.fetchExercises(muscleGroup: filter)
        } catch {
            self.error = error
        }
    }

    func create(_ draft: ExerciseDraft) async {
        do {
            let new = try await apiClient.createExercise(draft)
            exercises.insert(new, at: 0)
        } catch {
            self.error = error
        }
    }

    func update(id: String, _ draft: ExerciseDraft) async {
        do {
            let updated = try await apiClient.updateExercise(id: id, draft)
            if let idx = exercises.firstIndex(where: { $0.id == id }) {
                exercises[idx] = updated
            }
        } catch {
            self.error = error
        }
    }

    func delete(_ exercise: Exercise) async {
        do {
            try await apiClient.deleteExercise(id: exercise.id)
            exercises.removeAll { $0.id == exercise.id }
        } catch {
            self.error = error
        }
    }
}
