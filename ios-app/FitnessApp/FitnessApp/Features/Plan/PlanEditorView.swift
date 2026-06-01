import SwiftUI

struct PlanEditorView: View {
    let onSave: (String, TrainingGoal, Int) async -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var goal: TrainingGoal = .muscleGain
    @State private var daysPerWeek: Int = 3
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Plan-Details") {
                    TextField("Name", text: $name)
                    Picker("Ziel", selection: $goal) {
                        ForEach(TrainingGoal.allCases) { g in
                            Text(g.displayName).tag(g)
                        }
                    }
                    Stepper("Tage pro Woche: \(daysPerWeek)", value: $daysPerWeek, in: 1...7)
                }
            }
            .navigationTitle("Neuer Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Speichern") {
                        Task {
                            isSaving = true
                            await onSave(name, goal, daysPerWeek)
                            isSaving = false
                            dismiss()
                        }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || isSaving)
                }
            }
        }
    }
}

#Preview {
    PlanEditorView { _, _, _ in }
}
