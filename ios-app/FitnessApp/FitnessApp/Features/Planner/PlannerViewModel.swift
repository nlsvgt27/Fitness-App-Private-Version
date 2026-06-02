import Foundation
import Observation

@Observable
@MainActor
final class PlannerViewModel {
    var anchorDate: Date = Date()
    var days: [TrainingDay] = []
    var workoutTemplates: [Workout] = []
    var isLoading = false
    var error: Error?

    /// Wir laden bei `.task` nur einmal automatisch; sonst überschreiben wir
    /// frisch hinzugefügte Tage mit einer eventuell verzögerten Server-Antwort.
    var hasLoadedOnce = false

    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol = AppEnvironment.shared.apiClient) {
        self.apiClient = apiClient
    }

    var weekStart: Date { WeekHelpers.startOfWeek(containing: anchorDate) }
    var weekDays: [Date] { WeekHelpers.daysOfWeek(containing: anchorDate) }
    var weekLabel: String { WeekHelpers.germanWeekLabel(weekContaining: anchorDate) }

    func days(on date: Date) -> [TrainingDay] {
        days.filter { WeekHelpers.isSameDay($0.date, date) }
            .sorted { $0.date < $1.date }
    }

    func load() async {
        isLoading = true
        defer {
            isLoading = false
            hasLoadedOnce = true
        }
        do {
            async let daysResult = apiClient.fetchTrainingDays(weekStart: weekStart)
            async let workoutsResult = apiClient.fetchWorkouts()
            let (loadedDays, loadedWorkouts) = try await (daysResult, workoutsResult)
            self.days = loadedDays
            self.workoutTemplates = loadedWorkouts
        } catch {
            self.error = error
        }
    }

    /// Lädt nur, falls noch nie geladen wurde. Für `.task` beim ersten Erscheinen
    /// gedacht — pull-to-refresh und Wochen-Navigation rufen weiterhin `load()` direkt.
    func loadIfNeeded() async {
        guard !hasLoadedOnce else { return }
        await load()
    }

    func goPreviousWeek() {
        anchorDate = WeekHelpers.calendar.date(byAdding: .day, value: -7, to: anchorDate) ?? anchorDate
        Task { await load() }
    }

    func goNextWeek() {
        anchorDate = WeekHelpers.calendar.date(byAdding: .day, value: 7, to: anchorDate) ?? anchorDate
        Task { await load() }
    }

    func goToday() {
        anchorDate = Date()
        Task { await load() }
    }

    func scheduleWorkout(_ workout: Workout, on date: Date) async {
        do {
            let new = try await apiClient.scheduleWorkout(workoutId: workout.id, date: date)
            days.append(new)
        } catch {
            self.error = error
        }
    }

    func createEmptyDay(on date: Date, name: String = "Training") async -> TrainingDay? {
        do {
            let draft = TrainingDayDraft(
                date: date, name: name, sourceWorkoutID: nil, exercises: [], notes: ""
            )
            let new = try await apiClient.createTrainingDay(draft)
            days.append(new)
            return new
        } catch {
            self.error = error
            return nil
        }
    }

    func update(_ day: TrainingDay) async {
        let patch = TrainingDayUpdate(
            name: day.name,
            exercises: day.exercises,
            notes: day.notes,
            completed: day.completed
        )
        do {
            let updated = try await apiClient.updateTrainingDay(id: day.id, patch)
            if let idx = days.firstIndex(where: { $0.id == updated.id }) {
                days[idx] = updated
            }
        } catch {
            self.error = error
        }
    }

    func delete(_ day: TrainingDay) async {
        do {
            try await apiClient.deleteTrainingDay(id: day.id)
            days.removeAll { $0.id == day.id }
        } catch {
            self.error = error
        }
    }
}
