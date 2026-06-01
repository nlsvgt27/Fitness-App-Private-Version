import Foundation

protocol APIClientProtocol {
    func fetchPlans() async throws -> [FitnessPlan]
    func fetchPlan(id: String) async throws -> FitnessPlan
    func createPlan(name: String, goal: TrainingGoal, daysPerWeek: Int, workoutIds: [String]) async throws -> FitnessPlan
    func deletePlan(id: String) async throws

    func fetchWorkouts() async throws -> [Workout]
    func fetchWorkout(id: String) async throws -> Workout
    func createWorkout(name: String, description: String, exerciseIds: [String]) async throws -> Workout
    func deleteWorkout(id: String) async throws

    func fetchExercises(muscleGroup: MuscleGroup?) async throws -> [Exercise]
    func fetchExercise(id: String) async throws -> Exercise
    func createExercise(
        name: String,
        muscleGroups: [MuscleGroup],
        sets: Int,
        reps: Int,
        restSeconds: Int,
        description: String,
        videoURL: URL?
    ) async throws -> Exercise
    func deleteExercise(id: String) async throws

    func fetchProgress(workoutId: String?, limit: Int) async throws -> [ProgressEntry]
    func createProgress(_ entry: ProgressEntry) async throws -> ProgressEntry
    func fetchProgressStats() async throws -> ProgressStats

    func registerDeviceToken(_ token: String) async throws
}
