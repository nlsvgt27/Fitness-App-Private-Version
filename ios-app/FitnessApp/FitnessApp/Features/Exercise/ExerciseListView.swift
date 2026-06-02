import SwiftUI

struct ExerciseListView: View {
    @State private var viewModel = ExerciseViewModel()
    @State private var showingCreate = false
    @State private var editing: Exercise?

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.exercises.isEmpty {
                LoadingView()
            } else if viewModel.exercises.isEmpty {
                ContentUnavailableView(
                    "Noch keine Übungen",
                    systemImage: "figure.strengthtraining.traditional",
                    description: Text("Lege deine erste Übung an — Tippe oben rechts auf +.")
                )
            } else {
                List {
                    ForEach(viewModel.exercises) { ex in
                        NavigationLink(value: ex) { ExerciseRow(exercise: ex) }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    Task { await viewModel.delete(ex) }
                                } label: { Label("Löschen", systemImage: "trash") }
                                Button {
                                    editing = ex
                                } label: { Label("Bearbeiten", systemImage: "pencil") }
                                    .tint(AppColors.info)
                            }
                    }
                }
            }
        }
        .navigationTitle("Übungen")
        .screenBackground()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingCreate = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showingCreate) {
            ExerciseEditorView(title: "Neue Übung") { draft in
                await viewModel.create(draft)
            }
        }
        .sheet(item: $editing) { ex in
            ExerciseEditorView(
                initial: ExerciseDraft(from: ex),
                existingId: ex.id,
                title: "Übung bearbeiten"
            ) { draft in
                await viewModel.update(id: ex.id, draft)
            }
        }
        .alert("Fehler", isPresented: errorBinding) {
            Button("OK") { viewModel.error = nil }
        } message: {
            Text(viewModel.error?.localizedDescription ?? "")
        }
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.error != nil },
            set: { if !$0 { viewModel.error = nil } }
        )
    }
}
