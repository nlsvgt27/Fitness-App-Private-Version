import SwiftUI

/// Editor für ein Training-Template — Erstellen + Bearbeiten.
/// Mit Suchleiste in der Übungs-Bibliothek und Direkt-Anlegen neuer Übungen.
struct WorkoutTemplateEditorView: View {
    @Environment(\.dismiss) private var dismiss

    /// Falls gesetzt: Bearbeiten eines existierenden Templates; sonst Erstellen.
    let existing: Workout?
    let onSave: (_ name: String, _ description: String, _ exerciseIds: [String]) async -> Void

    @State private var name: String
    @State private var description: String
    @State private var selectedIds: Set<String>
    @State private var orderedSelection: [String]
    @State private var allExercises: [Exercise] = []
    @State private var query: String = ""
    @State private var loading = false
    @State private var saving = false
    @State private var showingCreateExercise = false

    private var apiClient: APIClientProtocol { AppEnvironment.shared.apiClient }

    init(
        existing: Workout? = nil,
        onSave: @escaping (_ name: String, _ description: String, _ exerciseIds: [String]) async -> Void
    ) {
        self.existing = existing
        self.onSave = onSave
        _name = State(initialValue: existing?.name ?? "")
        _description = State(initialValue: existing?.description ?? "")
        _selectedIds = State(initialValue: Set(existing?.exerciseIds ?? []))
        _orderedSelection = State(initialValue: existing?.exerciseIds ?? [])
    }

    private var isEditing: Bool { existing != nil }

    private var filteredExercises: [Exercise] {
        guard !query.isEmpty else { return allExercises }
        return allExercises.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Template") {
                    TextField("Name", text: $name)
                    TextField("Beschreibung", text: $description, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section(orderedSelection.isEmpty ? "Übungen" : "Ausgewählt (\(orderedSelection.count))") {
                    if orderedSelection.isEmpty {
                        Text("Tippe unten Übungen an, um sie hinzuzufügen.")
                            .font(.caption)
                            .foregroundStyle(AppColors.textSecondary)
                    } else {
                        ForEach(orderedSelection, id: \.self) { exId in
                            if let ex = allExercises.first(where: { $0.id == exId }) {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(AppColors.accent)
                                    Text(ex.name)
                                    Spacer()
                                    Button {
                                        toggle(ex.id)
                                    } label: {
                                        Image(systemName: "xmark.circle")
                                            .foregroundStyle(AppColors.textTertiary)
                                    }
                                }
                            }
                        }
                        .onMove { from, to in
                            orderedSelection.move(fromOffsets: from, toOffset: to)
                        }
                    }
                }

                Section("Übungs-Bibliothek") {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(AppColors.textSecondary)
                        TextField("Suchen…", text: $query)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }

                    Button {
                        showingCreateExercise = true
                    } label: {
                        Label("Neue Übung erstellen", systemImage: "plus.circle.fill")
                            .foregroundStyle(AppColors.accent)
                    }

                    if loading {
                        ProgressView()
                    } else if filteredExercises.isEmpty {
                        Text(query.isEmpty
                             ? "Noch keine Übungen — lege oben eine an."
                             : "Keine Treffer für „\(query)“.")
                            .font(.caption)
                            .foregroundStyle(AppColors.textSecondary)
                    } else {
                        ForEach(filteredExercises) { ex in
                            let selected = selectedIds.contains(ex.id)
                            Button {
                                toggle(ex.id)
                            } label: {
                                HStack {
                                    Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(selected ? AppColors.accent : AppColors.textTertiary)
                                    VStack(alignment: .leading) {
                                        Text(ex.name).foregroundStyle(AppColors.textPrimary)
                                        Text("\(ex.sets) × \(ex.reps) Wdh.")
                                            .font(.caption)
                                            .foregroundStyle(AppColors.textSecondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(isEditing ? "Template bearbeiten" : "Neues Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(saving ? "…" : "Speichern") {
                        Task {
                            saving = true
                            await onSave(name, description, orderedSelection)
                            saving = false
                            dismiss()
                        }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || orderedSelection.isEmpty || saving)
                }
            }
            .sheet(isPresented: $showingCreateExercise) {
                ExerciseEditorView(title: "Neue Übung") { draft in
                    do {
                        let created = try await apiClient.createExercise(draft)
                        allExercises.insert(created, at: 0)
                        toggle(created.id)
                    } catch {
                        // best-effort; Editor zeigt Fehler bei Bedarf selbst an
                    }
                }
            }
            .task { await loadExercises() }
        }
    }

    private func toggle(_ id: String) {
        if selectedIds.contains(id) {
            selectedIds.remove(id)
            orderedSelection.removeAll { $0 == id }
        } else {
            selectedIds.insert(id)
            orderedSelection.append(id)
        }
    }

    private func loadExercises() async {
        loading = true
        defer { loading = false }
        do {
            allExercises = try await apiClient.fetchExercises(muscleGroup: nil)
        } catch { /* best-effort */ }
    }
}
