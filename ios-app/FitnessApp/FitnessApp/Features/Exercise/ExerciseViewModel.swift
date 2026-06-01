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
}
