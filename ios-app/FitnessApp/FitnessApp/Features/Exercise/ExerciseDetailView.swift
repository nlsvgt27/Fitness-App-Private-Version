import SwiftUI

struct ExerciseDetailView: View {
    let exercise: Exercise
    @State private var current: Exercise
    @State private var editing = false

    private var apiClient: APIClientProtocol { AppEnvironment.shared.apiClient }

    init(exercise: Exercise) {
        self.exercise = exercise
        _current = State(initialValue: exercise)
    }

    var body: some View {
        // Verwende `current` (live aktualisiert nach Edit) statt `exercise`
        contentBody(for: current)
            .navigationTitle(current.name)
            .navigationBarTitleDisplayMode(.inline)
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { editing = true } label: {
                        Image(systemName: "pencil")
                    }
                }
            }
            .sheet(isPresented: $editing) {
                ExerciseEditorView(
                    initial: ExerciseDraft(from: current),
                    existingId: current.id,
                    title: "Übung bearbeiten"
                ) { draft in
                    do {
                        let updated = try await apiClient.updateExercise(id: current.id, draft)
                        self.current = updated
                    } catch { /* best-effort */ }
                }
            }
    }

    private func contentBody(for exercise: Exercise) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                mediaHeader(for: exercise)

                FitnessCard(title: "Übung", systemImage: "info.circle") {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("\(exercise.sets) × \(exercise.reps) Wdh.", systemImage: "repeat")
                        Label("\(exercise.restSeconds)s Pause", systemImage: "pause.circle")
                        if let w = exercise.defaultWeightKg {
                            Label("\(formatted(w)) kg Standardgewicht", systemImage: "scalemass")
                        }
                        if let machine = exercise.machine, !machine.isEmpty {
                            Label(machine, systemImage: "wrench.and.screwdriver")
                        }
                        if !exercise.aids.isEmpty {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "bag")
                                FlowLayout(spacing: 4) {
                                    ForEach(exercise.aids, id: \.self) { aid in
                                        Text(aid).font(.caption)
                                            .padding(.horizontal, 8).padding(.vertical, 3)
                                            .background(AppColors.surfaceElevated)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                        if !exercise.muscleGroups.isEmpty {
                            FlowLayout(spacing: 6) {
                                ForEach(exercise.muscleGroups) { group in
                                    Text(group.displayName)
                                        .font(AppTypography.caption)
                                        .padding(.horizontal, 8).padding(.vertical, 4)
                                        .background(AppColors.accent.opacity(0.18))
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                }

                if !exercise.description.isEmpty {
                    FitnessCard(title: "Beschreibung", systemImage: "text.alignleft") {
                        Text(exercise.description).font(AppTypography.body)
                    }
                }
            }
            .padding()
        }
    }

    @ViewBuilder
    private func mediaHeader(for exercise: Exercise) -> some View {
        if let url = exercise.imageURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty: AppColors.surface
                case .success(let img):
                    img.resizable().scaledToFill()
                case .failure: AppColors.surface
                @unknown default: AppColors.surface
                }
            }
            .frame(height: 220)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 14))
        } else if let url = exercise.videoURL {
            VideoPlayerView(url: url)
                .frame(height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        } else {
            RoundedRectangle(cornerRadius: 14)
                .fill(AppColors.surface)
                .frame(height: 160)
                .overlay {
                    Image(systemName: "dumbbell")
                        .font(.system(size: 40))
                        .foregroundStyle(AppColors.textTertiary)
                }
        }
    }

    private func formatted(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(value))
        }
        return String(format: "%.1f", value)
    }
}

#Preview {
    NavigationStack {
        ExerciseDetailView(exercise: MockData.benchPress)
    }
    .preferredColorScheme(.dark)
}
