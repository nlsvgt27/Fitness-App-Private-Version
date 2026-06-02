import SwiftUI

/// Editor zum Erstellen oder Bearbeiten einer Übung mit allen neuen Feldern:
/// Name, Sets, Reps, Standardgewicht, Bild, Beschreibung, Maschine, Hilfsmittel.
struct ExerciseEditorView: View {
    @Environment(\.dismiss) private var dismiss

    let title: String
    let existingId: String?
    let onSave: (ExerciseDraft) async -> Void

    @State private var draft: ExerciseDraft
    @State private var newAid: String = ""
    @State private var imageURLString: String
    @State private var saving = false

    init(initial: ExerciseDraft = ExerciseDraft(), existingId: String? = nil, title: String, onSave: @escaping (ExerciseDraft) async -> Void) {
        self.title = title
        self.existingId = existingId
        self.onSave = onSave
        _draft = State(initialValue: initial)
        _imageURLString = State(initialValue: initial.imageURL?.absoluteString ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Grunddaten") {
                    TextField("Name", text: $draft.name)
                    Stepper("Sets: \(draft.sets)", value: $draft.sets, in: 1...20)
                    Stepper("Reps: \(draft.reps)", value: $draft.reps, in: 1...50)
                    Stepper("Pause: \(draft.restSeconds)s", value: $draft.restSeconds, in: 0...600, step: 15)
                    HStack {
                        Text("Standardgewicht")
                        Spacer()
                        TextField("kg", value: $draft.defaultWeightKg, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }

                Section("Equipment") {
                    TextField("Maschine (optional)", text: Binding(
                        get: { draft.machine ?? "" },
                        set: { draft.machine = $0.isEmpty ? nil : $0 }
                    ))

                    aidsEditor
                }

                Section("Beschreibung & Bild") {
                    TextField("Bild-URL (optional)", text: $imageURLString)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)

                    if let url = URL(string: imageURLString), !imageURLString.isEmpty {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .empty:
                                ProgressView()
                            case .success(let img):
                                img.resizable().scaledToFit()
                                    .frame(maxHeight: 160)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            case .failure:
                                Label("Bild konnte nicht geladen werden", systemImage: "exclamationmark.triangle")
                                    .foregroundStyle(AppColors.warning)
                            @unknown default: EmptyView()
                            }
                        }
                    }

                    TextField("Beschreibung", text: $draft.description, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Muskelgruppen (optional)") {
                    muscleGroupsPicker
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(saving ? "…" : "Speichern") {
                        Task { await save() }
                    }
                    .disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty || saving)
                }
            }
        }
    }

    private var aidsEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("Hilfsmittel hinzufügen…", text: $newAid)
                    .submitLabel(.done)
                    .onSubmit(addAid)
                Button(action: addAid) {
                    Image(systemName: "plus.circle.fill").foregroundStyle(AppColors.accent)
                }
                .disabled(newAid.trimmingCharacters(in: .whitespaces).isEmpty)
            }

            if !draft.aids.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(draft.aids, id: \.self) { aid in
                        HStack(spacing: 4) {
                            Text(aid).font(.caption)
                            Button {
                                draft.aids.removeAll { $0 == aid }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppColors.surfaceElevated)
                        .clipShape(Capsule())
                    }
                }
            }
        }
    }

    private var muscleGroupsPicker: some View {
        FlowLayout(spacing: 6) {
            ForEach(MuscleGroup.allCases) { group in
                let selected = draft.muscleGroups.contains(group)
                Button {
                    if selected {
                        draft.muscleGroups.removeAll { $0 == group }
                    } else {
                        draft.muscleGroups.append(group)
                    }
                } label: {
                    Text(group.displayName)
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(selected ? AppColors.accent : AppColors.surfaceElevated)
                        .foregroundStyle(selected ? .white : AppColors.textPrimary)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func addAid() {
        let trimmed = newAid.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        if !draft.aids.contains(trimmed) {
            draft.aids.append(trimmed)
        }
        newAid = ""
    }

    private func save() async {
        saving = true
        defer { saving = false }
        draft.imageURL = URL(string: imageURLString.trimmingCharacters(in: .whitespaces))
        await onSave(draft)
        dismiss()
    }
}

/// Einfaches Flow-Layout für die Chips/Tags.
struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var height: CGFloat = 0
        var x: CGFloat = 0
        var rowHeight: CGFloat = 0
        for sub in subviews {
            let size = sub.sizeThatFits(.unspecified)
            if x + size.width > maxWidth {
                x = 0
                height += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        height += rowHeight
        return CGSize(width: maxWidth, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for sub in subviews {
            let size = sub.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            sub.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
