import Foundation

protocol APIClientProtocol {
    func fetchPlans() async throws -> [FitnessPlan]
    func fetchPlan(id: String) async throws -> FitnessPlan
    func createPlan(name: String, goal: TrainingGoal, daysPerWeek: Int, workoutIds: [String]) async throws -> FitnessPlan
    func deletePlan(id: String) async throws

    func fetchWorkouts() async throws -> [Workout]
    func fetchWorkout(id: String) async throws -> Workout
    func createWorkout(name: String, description: String, exerciseIds: [String]) async throws -> Workout
    func updateWorkout(id: String, name: String, description: String, exerciseIds: [String]) async throws -> Workout
    func deleteWorkout(id: String) async throws

    func fetchExercises(muscleGroup: MuscleGroup?) async throws -> [Exercise]
    func fetchExercise(id: String) async throws -> Exercise
    func createExercise(_ exercise: ExerciseDraft) async throws -> Exercise
    func updateExercise(id: String, _ exercise: ExerciseDraft) async throws -> Exercise
    func deleteExercise(id: String) async throws

    // Wochenplaner
    func fetchTrainingDays(weekStart: Date?) async throws -> [TrainingDay]
    func fetchTrainingDay(id: String) async throws -> TrainingDay
    func createTrainingDay(_ day: TrainingDayDraft) async throws -> TrainingDay
    func scheduleWorkout(workoutId: String, date: Date) async throws -> TrainingDay
    func updateTrainingDay(id: String, _ patch: TrainingDayUpdate) async throws -> TrainingDay
    func deleteTrainingDay(id: String) async throws

    func fetchProgress(workoutId: String?, limit: Int) async throws -> [ProgressEntry]
    func createProgress(_ entry: ProgressEntry) async throws -> ProgressEntry
    func fetchProgressStats() async throws -> ProgressStats

    func registerDeviceToken(_ token: String) async throws

    func chatWithGymbo(message: String, history: [ChatMessage]) async throws -> ChatBackendResponse
}
