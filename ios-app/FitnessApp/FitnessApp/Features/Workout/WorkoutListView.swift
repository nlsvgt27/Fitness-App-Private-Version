import SwiftUI

/// Liste der Training-Templates (intern weiterhin "Workout").
struct WorkoutListView: View {
    @State private var viewModel = WorkoutViewModel()
    @State private var showingEditor = false
    @State private var editing: Workout?

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.workouts.isEmpty {
                LoadingView("Trainings werden geladen…")
            } else if viewModel.workouts.isEmpty {
                ContentUnavailableView(
                    "Keine Templates",
                    systemImage: "list.bullet.rectangle",
                    description: Text("Lege ein Training-Template an — Tippe oben rechts auf +.")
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
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                Task { await viewModel.delete(workout) }
                            } label: { Label("Löschen", systemImage: "trash") }
                            Button {
                                editing = workout
                            } label: { Label("Bearbeiten", systemImage: "pencil") }
                                .tint(AppColors.info)
                        }
                    }
                }
            }
        }
        .navigationTitle("Trainings-Templates")
        .screenBackground()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingEditor = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showingEditor) {
            WorkoutTemplateEditorView { name, description, ids in
                await viewModel.create(name: name, description: description, exerciseIds: ids)
            }
        }
        .sheet(item: $editing) { workout in
            WorkoutTemplateEditorView(existing: workout) { name, description, ids in
                await viewModel.update(id: workout.id, name: name, description: description, exerciseIds: ids)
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
