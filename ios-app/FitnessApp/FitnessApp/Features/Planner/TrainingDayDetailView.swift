import SwiftUI

/// Detailansicht eines geplanten Trainingstags.
/// Hier können Übungen hinzugefügt/entfernt und einzelne Sätze (Gewicht/Reps) geloggt werden.
/// Änderungen an der Übungsliste beeinflussen das Workout-Template nicht.
struct TrainingDayDetailView: View {
    let dayId: String
    let onUpdate: (TrainingDay) async -> Void
    let onDelete: (TrainingDay) async -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var day: TrainingDay?
    @State private var allExercises: [Exercise] = []
    @State private var showingExercisePicker = false
    @State private var saving = false
    @State private var error: Error?

    private var apiClient: APIClientProtocol { AppEnvironment.shared.apiClient }

    var body: some View {
        Group {
            if let day {
                content(day)
            } else {
                LoadingView("Trainingstag wird geladen…")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if let day {
                    Menu {
                        Button(day.completed ? "Als offen markieren" : "Als erledigt markieren") {
                            Task { await toggleCompleted(day) }
                        }
                        Button("Tag löschen", role: .destructive) {
                            Task { await deleteDay(day) }
                        }
                    } label: { Image(systemName: "ellipsis.circle") }
                }
            }
        }
        .sheet(isPresented: $showingExercisePicker) {
            ExercisePickerSheet { picked in
                Task { await addExercise(picked) }
            }
        }
        .alert("Fehler", isPresented: errorBinding) {
            Button("OK") { error = nil }
        } message: {
            Text(error?.localizedDescription ?? "")
        }
        .task { await load() }
        .screenBackground()
    }

    @ViewBuilder
    private func content(_ day: TrainingDay) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header(day)

                ForEach(Array(day.exercises.enumerated()), id: \.element.exerciseID) { idx, scheduled in
                    exerciseCard(scheduled: scheduled, indexInDay: idx)
                }

                Button {
                    showingExercisePicker = true
                } label: {
                    Label("Übung hinzufügen", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(AppColors.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .tint(AppColors.accent)
            }
            .padding()
        }
    }

    private func header(_ day: TrainingDay) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(day.name.isEmpty ? "Training" : day.name)
                .font(AppTypography.largeTitle)
            HStack(spacing: 6) {
                Image(systemName: "calendar")
                Text(formatted(day.date))
                if day.completed {
                    Text("• Erledigt").foregroundStyle(AppColors.success)
                }
            }
            .font(AppTypography.caption)
            .foregroundStyle(AppColors.textSecondary)
        }
    }

    private func exerciseCard(scheduled: ScheduledExercise, indexInDay: Int) -> some View {
        FitnessCard(title: scheduled.name.isEmpty ? "Übung" : scheduled.name, systemImage: "figure.strengthtraining.traditional") {
            VStack(spacing: 8) {
                ForEach(Array(scheduled.sets.enumerated()), id: \.element.id) { setIdx, set in
                    setRow(exerciseIndex: indexInDay, setIndex: setIdx, set: set)
                }

                HStack {
                    Button {
                        Task { await addSet(to: indexInDay) }
                    } label: {
                        Label("Satz", systemImage: "plus.circle")
                    }
                    Spacer()
                    Button(role: .destructive) {
                        Task { await removeExercise(at: indexInDay) }
                    } label: {
                        Label("Übung entfernen", systemImage: "trash")
                            .font(.caption)
                    }
                }
                .font(.callout)
                .padding(.top, 4)
            }
        }
    }

    private func setRow(exerciseIndex: Int, setIndex: Int, set: ScheduledSet) -> some View {
        HStack(spacing: 10) {
            Text("\(setIndex + 1).")
                .font(AppTypography.headline)
                .frame(width: 24, alignment: .leading)

            HStack(spacing: 4) {
                TextField("Reps", value: bindingFor(reps: exerciseIndex, set: setIndex), format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .frame(width: 50)
                    .padding(.vertical, 6)
                    .background(AppColors.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                Text("Reps").font(.caption).foregroundStyle(AppColors.textSecondary)
            }

            HStack(spacing: 4) {
                TextField("kg", value: bindingFor(weight: exerciseIndex, set: setIndex), format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .frame(width: 60)
                    .padding(.vertical, 6)
                    .background(AppColors.surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                Text("kg").font(.caption).foregroundStyle(AppColors.textSecondary)
            }

            Spacer()

            Button {
                Task { await toggleSet(exerciseIndex: exerciseIndex, setIndex: setIndex) }
            } label: {
                Image(systemName: set.completed ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(set.completed ? AppColors.success : AppColors.textSecondary)
            }
            .buttonStyle(.plain)

            Button {
                Task { await removeSet(exerciseIndex: exerciseIndex, setIndex: setIndex) }
            } label: {
                Image(systemName: "minus.circle")
                    .foregroundStyle(AppColors.textTertiary)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Bindings & Mutations

    private func bindingFor(reps exIdx: Int, set setIdx: Int) -> Binding<Int> {
        Binding<Int>(
            get: { day?.exercises[safe: exIdx]?.sets[safe: setIdx]?.reps ?? 0 },
            set: { newVal in
                guard var d = day else { return }
                d.exercises[exIdx].sets[setIdx].reps = newVal
                day = d
                Task { await save(d) }
            }
        )
    }

    private func bindingFor(weight exIdx: Int, set setIdx: Int) -> Binding<Double> {
        Binding<Double>(
            get: { day?.exercises[safe: exIdx]?.sets[safe: setIdx]?.weightKg ?? 0 },
            set: { newVal in
                guard var d = day else { return }
                d.exercises[exIdx].sets[setIdx].weightKg = newVal
                day = d
                Task { await save(d) }
            }
        )
    }

    private func toggleSet(exerciseIndex: Int, setIndex: Int) async {
        guard var d = day else { return }
        d.exercises[exerciseIndex].sets[setIndex].completed.toggle()
        day = d
        await save(d)
    }

    private func addSet(to exerciseIndex: Int) async {
        guard var d = day else { return }
        let last = d.exercises[exerciseIndex].sets.last
        d.exercises[exerciseIndex].sets.append(
            ScheduledSet(reps: last?.reps ?? 10, weightKg: last?.weightKg ?? 0)
        )
        day = d
        await save(d)
    }

    private func removeSet(exerciseIndex: Int, setIndex: Int) async {
        guard var d = day else { return }
        d.exercises[exerciseIndex].sets.remove(at: setIndex)
        day = d
        await save(d)
    }

    private func removeExercise(at idx: Int) async {
        guard var d = day else { return }
        d.exercises.remove(at: idx)
        day = d
        await save(d)
    }

    private func addExercise(_ ex: Exercise) async {
        guard var d = day else { return }
        let sets = (0..<ex.sets).map { _ in
            ScheduledSet(reps: ex.reps, weightKg: ex.defaultWeightKg ?? 0)
        }
        d.exercises.append(ScheduledExercise(exerciseID: ex.id, name: ex.name, sets: sets))
        day = d
        await save(d)
    }

    private func toggleCompleted(_ d: TrainingDay) async {
        var updated = d
        updated.completed.toggle()
        day = updated
        await save(updated)
    }

    private func deleteDay(_ d: TrainingDay) async {
        await onDelete(d)
        dismiss()
    }

    private func save(_ d: TrainingDay) async {
        saving = true
        defer { saving = false }
        await onUpdate(d)
    }

    private func load() async {
        do {
            async let dayResult = apiClient.fetchTrainingDay(id: dayId)
            async let exsResult = apiClient.fetchExercises(muscleGroup: nil)
            let (loadedDay, loadedExercises) = try await (dayResult, exsResult)
            self.day = loadedDay
            self.allExercises = loadedExercises
        } catch {
            self.error = error
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(get: { error != nil }, set: { if !$0 { error = nil } })
    }

    private func formatted(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "de_DE")
        fmt.dateFormat = "EEEE, d. MMMM"
        return fmt.string(from: date)
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
