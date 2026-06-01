import Foundation

/// In-Memory-Mock für Standalone-Betrieb (kein Backend nötig).
final class MockAPIClient: APIClientProtocol {
    private var plans: [FitnessPlan]
    private var workouts: [Workout]
    private var exercises: [Exercise]
    private var progress: [ProgressEntry]

    init(
        plans: [FitnessPlan] = MockData.plans,
        workouts: [Workout] = MockData.workouts,
        exercises: [Exercise] = MockData.exercises,
        progress: [ProgressEntry] = MockData.progress
    ) {
        self.plans = plans
        self.workouts = workouts
        self.exercises = exercises
        self.progress = progress
    }

    private func simulateLatency() async {
        try? await Task.sleep(nanoseconds: 200_000_000)
    }

    // MARK: - Plans

    func fetchPlans() async throws -> [FitnessPlan] {
        await simulateLatency()
        return plans
    }

    func fetchPlan(id: String) async throws -> FitnessPlan {
        await simulateLatency()
        guard let p = plans.first(where: { $0.id == id }) else {
            throw NetworkError.httpStatus(404, "Plan nicht gefunden")
        }
        return p
    }

    func createPlan(name: String, goal: TrainingGoal, daysPerWeek: Int, workoutIds: [String]) async throws -> FitnessPlan {
        await simulateLatency()
        let plan = FitnessPlan(
            id: UUID().uuidString,
            name: name,
            goal: goal,
            daysPerWeek: daysPerWeek,
            workoutIds: workoutIds
        )
        plans.append(plan)
        return plan
    }

    func deletePlan(id: String) async throws {
        await simulateLatency()
        plans.removeAll { $0.id == id }
    }

    // MARK: - Workouts

    func fetchWorkouts() async throws -> [Workout] {
        await simulateLatency()
        return workouts
    }

    func fetchWorkout(id: String) async throws -> Workout {
        await simulateLatency()
        guard let w = workouts.first(where: { $0.id == id }) else {
            throw NetworkError.httpStatus(404, "Workout nicht gefunden")
        }
        return w
    }

    func createWorkout(name: String, description: String, exerciseIds: [String]) async throws -> Workout {
        await simulateLatency()
        let workout = Workout(
            id: UUID().uuidString,
            name: name,
            description: description,
            exerciseIds: exerciseIds
        )
        workouts.append(workout)
        return workout
    }

    func deleteWorkout(id: String) async throws {
        await simulateLatency()
        workouts.removeAll { $0.id == id }
    }

    // MARK: - Exercises

    func fetchExercises(muscleGroup: MuscleGroup?) async throws -> [Exercise] {
        await simulateLatency()
        if let group = muscleGroup {
            return exercises.filter { $0.muscleGroups.contains(group) }
        }
        return exercises
    }

    func fetchExercise(id: String) async throws -> Exercise {
        await simulateLatency()
        guard let e = exercises.first(where: { $0.id == id }) else {
            throw NetworkError.httpStatus(404, "Übung nicht gefunden")
        }
        return e
    }

    func createExercise(
        name: String,
        muscleGroups: [MuscleGroup],
        sets: Int,
        reps: Int,
        restSeconds: Int,
        description: String,
        videoURL: URL?
    ) async throws -> Exercise {
        await simulateLatency()
        let exercise = Exercise(
            id: UUID().uuidString,
            name: name,
            muscleGroups: muscleGroups,
            sets: sets,
            reps: reps,
            restSeconds: restSeconds,
            description: description,
            videoURL: videoURL
        )
        exercises.append(exercise)
        return exercise
    }

    func deleteExercise(id: String) async throws {
        await simulateLatency()
        exercises.removeAll { $0.id == id }
    }

    // MARK: - Progress

    func fetchProgress(workoutId: String?, limit: Int) async throws -> [ProgressEntry] {
        await simulateLatency()
        let filtered = workoutId.map { id in progress.filter { $0.workoutId == id } } ?? progress
        return Array(filtered.sorted { $0.date > $1.date }.prefix(limit))
    }

    func createProgress(_ entry: ProgressEntry) async throws -> ProgressEntry {
        await simulateLatency()
        progress.append(entry)
        return entry
    }

    func fetchProgressStats() async throws -> ProgressStats {
        await simulateLatency()
        return MockData.stats
    }

    // MARK: - Notifications

    func registerDeviceToken(_ token: String) async throws {
        await simulateLatency()
    }
}
