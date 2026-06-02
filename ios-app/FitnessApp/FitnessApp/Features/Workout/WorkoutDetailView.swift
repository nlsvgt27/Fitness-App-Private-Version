import SwiftUI

struct WorkoutDetailView: View {
    let workout: Workout
    @State private var current: Workout
    @State private var exercises: [Exercise] = []
    @State private var isLoading = false
    @State private var editing = false
    private let apiClient = AppEnvironment.shared.apiClient

    init(workout: Workout) {
        self.workout = workout
        _current = State(initialValue: workout)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if !current.description.isEmpty {
                    FitnessCard(title: "Beschreibung", systemImage: "text.alignleft") {
                        Text(current.description).font(AppTypography.body)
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

                NavigationLink(value: NavigateToPlayer(workout: current)) {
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
        .navigationTitle(current.name)
        .screenBackground()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { editing = true } label: { Image(systemName: "pencil") }
            }
        }
        .sheet(isPresented: $editing) {
            WorkoutTemplateEditorView(existing: current) { name, description, ids in
                do {
                    let updated = try await apiClient.updateWorkout(
                        id: current.id, name: name, description: description, exerciseIds: ids
                    )
                    self.current = updated
                    await load()
                } catch { /* best-effort */ }
            }
        }
        .task { await load() }
    }

    private func load() async {
        guard !current.exerciseIds.isEmpty else {
            exercises = []
            return
        }
        isLoading = true
        defer { isLoading = false }
        do {
            let all = try await apiClient.fetchExercises(muscleGroup: nil)
            exercises = current.exerciseIds.compactMap { id in all.first(where: { $0.id == id }) }
        } catch {
            exercises = []
        }
    }
}
