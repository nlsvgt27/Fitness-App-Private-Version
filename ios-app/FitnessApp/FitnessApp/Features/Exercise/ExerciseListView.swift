import SwiftUI

struct ExerciseListView: View {
    @State private var viewModel = ExerciseViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Muskelgruppe", selection: $viewModel.filter) {
                    Text("Alle").tag(MuscleGroup?.none)
                    ForEach(MuscleGroup.allCases) { group in
                        Text(group.displayName).tag(MuscleGroup?.some(group))
                    }
                }
                .pickerStyle(.menu)
                .padding(.horizontal)

                if viewModel.isLoading && viewModel.exercises.isEmpty {
                    LoadingView()
                } else {
                    List(viewModel.exercises) { exercise in
                        NavigationLink(value: exercise) { ExerciseRow(exercise: exercise) }
                    }
                }
            }
            .navigationTitle("Übungen")
            .navigationDestination(for: Exercise.self) { ExerciseDetailView(exercise: $0) }
            .alert("Fehler", isPresented: errorBinding) {
                Button("OK") { viewModel.error = nil }
            } message: {
                Text(viewModel.error?.localizedDescription ?? "")
            }
            .task { await viewModel.load() }
            .onChange(of: viewModel.filter) { _, _ in
                Task { await viewModel.load() }
            }
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.error != nil },
            set: { if !$0 { viewModel.error = nil } }
        )
    }
}
