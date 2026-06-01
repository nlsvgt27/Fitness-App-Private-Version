import SwiftUI

struct ExerciseDetailView: View {
    let exercise: Exercise

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let url = exercise.videoURL {
                    VideoPlayerView(url: url)
                        .frame(height: 240)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                } else {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(AppColors.cardBackground)
                        .frame(height: 200)
                        .overlay {
                            Image(systemName: "video.slash")
                                .font(.system(size: 40))
                                .foregroundStyle(.tertiary)
                        }
                }

                FitnessCard(title: "Übung", systemImage: "info.circle") {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("\(exercise.sets) × \(exercise.reps) Wdh.", systemImage: "repeat")
                        Label("\(exercise.restSeconds)s Pause", systemImage: "pause.circle")
                        HStack {
                            ForEach(exercise.muscleGroups) { group in
                                Text(group.displayName)
                                    .font(AppTypography.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(AppColors.accent.opacity(0.15))
                                    .clipShape(Capsule())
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
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ExerciseDetailView(exercise: MockData.benchPress)
    }
}
