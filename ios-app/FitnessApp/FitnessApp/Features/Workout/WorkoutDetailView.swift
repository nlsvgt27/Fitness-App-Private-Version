import SwiftUI

struct WorkoutDetailView: View {
    let workout: Workout
    @State private var exercises: [Exercise] = []
    @State private var isLoading = false
    private let apiClient = AppEnvironment.shared.apiClient

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if !workout.description.isEmpty {
                    FitnessCard(title: "Beschreibung", systemImage: "text.alignleft") {
                        Text(workout.description).font(AppTypography.body)
                    }
                }

                FitnessCard(title: "Übungen", systemImage: "list.bullet") {
                    if exercises.isEmpty {
                        Text(isLoading ? "Lädt…" : "Keine Übungen.")
                            .font(AppTypography.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        VStack(spacing: 12) {
                            ForEach(exercises) { exercise in
                                NavigationLink(value: exercise) {
                                    ExerciseRow(exercise: exercise)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                NavigationLink(value: NavigateToPlayer(workout: workout)) {
                    Label("Training starten", systemImage: "play.fill")
                        .font(AppTypography.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.accent)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding()
        }
        .navigationTitle(workout.name)
        .navigationDestination(for: Exercise.self) { ExerciseDetailView(exercise: $0) }
        .navigationDestination(for: NavigateToPlayer.self) { nav in
            WorkoutPlayerView(workout: nav.workout, exercises: exercises)
        }
        .task { await load() }
    }

    private func load() async {
        guard !workout.exerciseIds.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let all = try await apiClient.fetchExercises(muscleGroup: nil)
            exercises = workout.exerciseIds.compactMap { id in all.first(where: { $0.id == id }) }
        } catch {
            exercises = []
        }
    }
}

private struct NavigateToPlayer: Hashable {
    let workout: Workout
}
