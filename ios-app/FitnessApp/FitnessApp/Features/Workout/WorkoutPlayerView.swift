import SwiftUI

struct WorkoutPlayerView: View {
    let workout: Workout

    @State private var exercises: [Exercise] = []
    @State private var currentIndex: Int = 0
    @State private var startDate: Date = Date()
    @State private var completedSets: [String: Int] = [:]
    @State private var isLoading = true

    private let apiClient = AppEnvironment.shared.apiClient
    private var current: Exercise? { exercises[safe: currentIndex] }

    var body: some View {
        VStack(spacing: 24) {
            if isLoading {
                LoadingView("Übungen werden geladen…")
            } else if let current {
                ProgressBar(value: Double(currentIndex + 1) / Double(max(exercises.count, 1)))
                    .padding(.horizontal)

                FitnessCard(title: current.name, systemImage: "dumbbell.fill") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("\(current.sets) Sätze × \(current.reps) Wiederholungen")
                            .font(AppTypography.headline)
                        if !current.description.isEmpty {
                            Text(current.description).font(AppTypography.body)
                        }
                        Text("Pause: \(current.restSeconds) Sek.")
                            .font(AppTypography.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                VStack {
                    Text("Erledigte Sätze: \(completedSets[current.id, default: 0]) / \(current.sets)")
                    HStack {
                        Button("Satz +") {
                            let done = completedSets[current.id, default: 0]
                            if done < current.sets { completedSets[current.id] = done + 1 }
                        }
                        .buttonStyle(.borderedProminent)

                        Button("Reset") { completedSets[current.id] = 0 }
                            .buttonStyle(.bordered)
                    }
                }

                Spacer()

                HStack {
                    Button {
                        currentIndex = max(0, currentIndex - 1)
                    } label: { Label("Zurück", systemImage: "chevron.left") }
                        .disabled(currentIndex == 0)

                    Spacer()

                    if currentIndex == exercises.count - 1 {
                        Button("Fertig") { /* Hook fürs spätere Logging */ }
                            .buttonStyle(.borderedProminent)
                    } else {
                        Button {
                            currentIndex += 1
                        } label: { Label("Weiter", systemImage: "chevron.right") }
                            .buttonStyle(.borderedProminent)
                    }
                }
                .padding()
            } else {
                ContentUnavailableView("Keine Übungen", systemImage: "exclamationmark.triangle")
            }
        }
        .padding(.top)
        .navigationTitle(workout.name)
        .navigationBarTitleDisplayMode(.inline)
        .screenBackground()
        .task { await load() }
    }

    private func load() async {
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

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
