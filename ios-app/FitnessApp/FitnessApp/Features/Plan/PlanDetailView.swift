import SwiftUI

struct PlanDetailView: View {
    let plan: FitnessPlan
    @State private var workouts: [Workout] = []
    @State private var isLoading = false
    private let apiClient = AppEnvironment.shared.apiClient

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                FitnessCard(title: "Details", systemImage: "info.circle") {
                    VStack(alignment: .leading, spacing: 8) {
                        Label(plan.goal.displayName, systemImage: "target")
                        Label("\(plan.daysPerWeek) Trainingstage / Woche", systemImage: "calendar")
                        Label("\(plan.workoutIds.count) Workouts", systemImage: "list.bullet")
                    }
                    .font(AppTypography.body)
                }

                FitnessCard(title: "Workouts", systemImage: "figure.strengthtraining.traditional") {
                    if workouts.isEmpty {
                        Text(isLoading ? "Lädt…" : "Keine Workouts zugeordnet.")
                            .font(AppTypography.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(workouts) { workout in
                                NavigationLink(value: workout) {
                                    HStack {
                                        Text(workout.name).font(AppTypography.headline)
                                        Spacer()
                                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(plan.name)
        .navigationDestination(for: Workout.self) { workout in
            WorkoutDetailView(workout: workout)
        }
        .task { await loadWorkouts() }
    }

    private func loadWorkouts() async {
        guard !plan.workoutIds.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let all = try await apiClient.fetchWorkouts()
            workouts = all.filter { plan.workoutIds.contains($0.id) }
        } catch {
            workouts = []
        }
    }
}
