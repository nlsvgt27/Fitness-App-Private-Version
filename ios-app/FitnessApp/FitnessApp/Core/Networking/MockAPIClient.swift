import Foundation

/// In-Memory-Mock für Standalone-Betrieb (kein Backend nötig).
final class MockAPIClient: APIClientProtocol {
    private var plans: [FitnessPlan]
    private var workouts: [Workout]
    private var exercises: [Exercise]
    private var progress: [ProgressEntry]
    private var trainingDays: [TrainingDay]

    init(
        plans: [FitnessPlan] = MockData.plans,
        workouts: [Workout] = MockData.workouts,
        exercises: [Exercise] = MockData.exercises,
        progress: [ProgressEntry] = MockData.progress,
        trainingDays: [TrainingDay] = MockData.trainingDays
    ) {
        self.plans = plans
        self.workouts = workouts
        self.exercises = exercises
        self.progress = progress
        self.trainingDays = trainingDays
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

    func updateWorkout(id: String, name: String, description: String, exerciseIds: [String]) async throws -> Workout {
        await simulateLatency()
        guard let idx = workouts.firstIndex(where: { $0.id == id }) else {
            throw NetworkError.httpStatus(404, "Workout nicht gefunden")
        }
        let updated = Workout(id: id, name: name, description: description, exerciseIds: exerciseIds)
        workouts[idx] = updated
        return updated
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

    func createExercise(_ draft: ExerciseDraft) async throws -> Exercise {
        await simulateLatency()
        let exercise = Exercise(
            id: UUID().uuidString,
            name: draft.name,
            sets: draft.sets,
            reps: draft.reps,
            restSeconds: draft.restSeconds,
            defaultWeightKg: draft.defaultWeightKg,
            description: draft.description,
            imageURL: draft.imageURL,
            videoURL: draft.videoURL,
            machine: draft.machine,
            aids: draft.aids,
            muscleGroups: draft.muscleGroups
        )
        exercises.append(exercise)
        return exercise
    }

    func updateExercise(id: String, _ draft: ExerciseDraft) async throws -> Exercise {
        await simulateLatency()
        guard let idx = exercises.firstIndex(where: { $0.id == id }) else {
            throw NetworkError.httpStatus(404, "Übung nicht gefunden")
        }
        let updated = Exercise(
            id: id,
            name: draft.name,
            sets: draft.sets,
            reps: draft.reps,
            restSeconds: draft.restSeconds,
            defaultWeightKg: draft.defaultWeightKg,
            description: draft.description,
            imageURL: draft.imageURL,
            videoURL: draft.videoURL,
            machine: draft.machine,
            aids: draft.aids,
            muscleGroups: draft.muscleGroups
        )
        exercises[idx] = updated
        return updated
    }

    func deleteExercise(id: String) async throws {
        await simulateLatency()
        exercises.removeAll { $0.id == id }
    }

    // MARK: - TrainingDays

    private static let weekCalendar: Calendar = {
        var cal = Calendar(identifier: .iso8601)
        cal.firstWeekday = 2 // Montag
        return cal
    }()

    private func weekRange(for date: Date) -> (Date, Date) {
        let cal = MockAPIClient.weekCalendar
        let start = cal.dateInterval(of: .weekOfYear, for: date)?.start ?? date
        let end = cal.date(byAdding: .day, value: 7, to: start) ?? date
        return (start, end)
    }

    func fetchTrainingDays(weekStart: Date?) async throws -> [TrainingDay] {
        await simulateLatency()
        let anchor = weekStart ?? Date()
        let (start, end) = weekRange(for: anchor)
        return trainingDays.filter { $0.date >= start && $0.date < end }
            .sorted { $0.date < $1.date }
    }

    func fetchTrainingDay(id: String) async throws -> TrainingDay {
        await simulateLatency()
        guard let day = trainingDays.first(where: { $0.id == id }) else {
            throw NetworkError.httpStatus(404, "Trainingstag nicht gefunden")
        }
        return day
    }

    func createTrainingDay(_ draft: TrainingDayDraft) async throws -> TrainingDay {
        await simulateLatency()
        let day = TrainingDay(
            id: UUID().uuidString,
            date: draft.date,
            name: draft.name,
            sourceWorkoutID: draft.sourceWorkoutID,
            exercises: draft.exercises,
            notes: draft.notes
        )
        trainingDays.append(day)
        return day
    }

    func scheduleWorkout(workoutId: String, date: Date) async throws -> TrainingDay {
        await simulateLatency()
        guard let workout = workouts.first(where: { $0.id == workoutId }) else {
            throw NetworkError.httpStatus(404, "Training-Template nicht gefunden")
        }
        let scheduled: [ScheduledExercise] = workout.exerciseIds.compactMap { exId in
            guard let ex = exercises.first(where: { $0.id == exId }) else { return nil }
            let sets = (0..<ex.sets).map { _ in
                ScheduledSet(reps: ex.reps, weightKg: ex.defaultWeightKg ?? 0)
            }
            return ScheduledExercise(exerciseID: exId, name: ex.name, sets: sets)
        }
        let day = TrainingDay(
            id: UUID().uuidString,
            date: date,
            name: workout.name,
            sourceWorkoutID: workoutId,
            exercises: scheduled
        )
        trainingDays.append(day)
        return day
    }

    func updateTrainingDay(id: String, _ patch: TrainingDayUpdate) async throws -> TrainingDay {
        await simulateLatency()
        guard let idx = trainingDays.firstIndex(where: { $0.id == id }) else {
            throw NetworkError.httpStatus(404, "Trainingstag nicht gefunden")
        }
        var d = trainingDays[idx]
        if let n = patch.name { d.name = n }
        if let ex = patch.exercises { d.exercises = ex }
        if let n = patch.notes { d.notes = n }
        if let c = patch.completed { d.completed = c }
        trainingDays[idx] = d
        return d
    }

    func deleteTrainingDay(id: String) async throws {
        await simulateLatency()
        trainingDays.removeAll { $0.id == id }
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

    // MARK: - Chat (Gymbo)

    func chatWithGymbo(message: String, history: [ChatMessage]) async throws -> ChatBackendResponse {
        await simulateLatency()
        let lower = message.lowercased()
        let reply: String
        if lower.contains("plan") {
            reply = "Klar — du hast aktuell \(plans.count) Pläne. Wenn du willst, lege ich dir einen neuen Push/Pull/Legs-Plan an. Sag einfach Bescheid!"
        } else if lower.contains("pr") || lower.contains("personal record") {
            reply = "Im Mock-Modus habe ich keine echten Logs — sobald das Backend läuft, ziehe ich deine PRs direkt aus deinen Progress-Einträgen."
        } else if lower.contains("workout") {
            reply = "Du hast \(workouts.count) Workouts gespeichert. Welches willst du loggen?"
        } else {
            reply = "Hey, ich bin Gymbo 💪. Ich helfe dir beim Tracken, Planen und PRs jagen. Frag mich z.B. nach deinem Wochenplan oder logg ein Workout!"
        }
        return ChatBackendResponse(reply: reply, toolCalls: [])
    }
}
