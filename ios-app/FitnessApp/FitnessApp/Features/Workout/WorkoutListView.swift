import SwiftUI

struct WorkoutListView: View {
    @State private var viewModel = WorkoutViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.workouts.isEmpty {
                    LoadingView("Workouts werden geladen…")
                } else if viewModel.workouts.isEmpty {
                    ContentUnavailableView(
                        "Keine Workouts",
                        systemImage: "figure.strengthtraining.traditional",
                        description: Text("Lege ein Workout an, um zu starten.")
                    )
                } else {
                    List {
                        ForEach(viewModel.workouts) { workout in
                            NavigationLink(value: workout) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(workout.name).font(AppTypography.headline)
                                    if !workout.description.isEmpty {
                                        Text(workout.description)
                                            .font(AppTypography.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                    }
                                    Text("\(workout.exerciseIds.count) Übungen")
                                        .font(AppTypography.caption)
                                        .foregroundStyle(.tertiary)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .onDelete { indexSet in
                            Task {
                                for i in indexSet { await viewModel.delete(viewModel.workouts[i]) }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Training")
            .navigationDestination(for: Workout.self) { workout in
                WorkoutDetailView(workout: workout)
            }
            .alert("Fehler", isPresented: errorBinding) {
                Button("OK") { viewModel.error = nil }
            } message: {
                Text(viewModel.error?.localizedDescription ?? "")
            }
            .task { await viewModel.load() }
            .refreshable { await viewModel.load() }
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.error != nil },
            set: { if !$0 { viewModel.error = nil } }
        )
    }
}

#Preview {
    WorkoutListView()
}
