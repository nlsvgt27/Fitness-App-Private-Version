import SwiftUI

/// Vollbild-Sheet zum Hinzufügen einer Übung — mit Suchleiste oben,
/// Übungsliste unten und einem dauerhaft sichtbaren "Neue Übung"-Button.
struct ExercisePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSelect: (Exercise) -> Void

    @State private var exercises: [Exercise] = []
    @State private var query: String = ""
    @State private var isLoading = false
    @State private var showingCreate = false
    @State private var error: Error?

    private var apiClient: APIClientProtocol { AppEnvironment.shared.apiClient }

    private var filtered: [Exercise] {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return exercises }
        let q = query.trimmingCharacters(in: .whitespaces)
        return exercises.filter { ex in
            ex.name.localizedCaseInsensitiveContains(q)
                || (ex.machine ?? "").localizedCaseInsensitiveContains(q)
                || ex.muscleGroups.contains { $0.displayName.localizedCaseInsensitiveContains(q) }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    searchBar
                    Divider().background(AppColors.divider)

                    if isLoading && exercises.isEmpty {
                        LoadingView("Übungen werden geladen…")
                    } else if filtered.isEmpty {
                        emptyState
                    } else {
                        list
                    }
                }
            }
            .navigationTitle("Übung hinzufügen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingCreate = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Neue Übung erstellen")
                }
            }
            .sheet(isPresented: $showingCreate) {
                ExerciseEditorView(title: "Neue Übung") { draft in
                    do {
                        let created = try await apiClient.createExercise(draft)
                        exercises.insert(created, at: 0)
                        // Direkt der Liste hinzufügen + zurück zur Detail-Ansicht
                        onSelect(created)
                        dismiss()
                    } catch {
                        self.error = error
                    }
                }
            }
            .alert("Fehler", isPresented: errorBinding) {
                Button("OK") { error = nil }
            } message: {
                Text(error?.localizedDescription ?? "")
            }
            .task { await load() }
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AppColors.textSecondary)
                TextField("Übung, Muskelgruppe, Maschine…", text: $query)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                if !query.isEmpty {
                    Button {
                        query = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(AppColors.textTertiary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(AppColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
        .padding(.bottom, 10)
    }

    // MARK: - List

    private var list: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(filtered) { ex in
                    Button {
                        onSelect(ex)
                        dismiss()
                    } label: {
                        row(ex)
                    }
                    .buttonStyle(.plain)
                }

                // Auch unten erreichbar: neuer Eintrag
                createButton
                    .padding(.top, 12)
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 24)
        }
    }

    private func row(_ ex: Exercise) -> some View {
        HStack(spacing: 12) {
            thumbnail(for: ex)

            VStack(alignment: .leading, spacing: 4) {
                Text(ex.name).font(AppTypography.headline)
                HStack(spacing: 6) {
                    Text("\(ex.sets) × \(ex.reps)")
                        .font(.caption)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(AppColors.surfaceElevated)
                        .clipShape(Capsule())
                    if let w = ex.defaultWeightKg {
                        Text("\(formatted(w)) kg")
                            .font(.caption)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(AppColors.surfaceElevated)
                            .clipShape(Capsule())
                    }
                    if let machine = ex.machine, !machine.isEmpty {
                        Text(machine)
                            .font(.caption)
                            .lineLimit(1)
                            .foregroundStyle(AppColors.textSecondary)
                    }
                }
            }
            Spacer()
            Image(systemName: "plus.circle.fill")
                .font(.title3)
                .foregroundStyle(AppColors.accent)
        }
        .padding(12)
        .background(AppColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
    private func thumbnail(for ex: Exercise) -> some View {
        if let url = ex.imageURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let img): img.resizable().scaledToFill()
                default: AppColors.surfaceElevated
                }
            }
            .frame(width: 44, height: 44)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: 8).fill(AppColors.surfaceElevated)
                Image(systemName: "dumbbell.fill")
                    .foregroundStyle(AppColors.accent)
            }
            .frame(width: 44, height: 44)
        }
    }

    private var createButton: some View {
        Button {
            showingCreate = true
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Neue Übung erstellen")
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(AppColors.textTertiary)
            }
            .padding(14)
            .background(
                LinearGradient(
                    colors: [AppColors.gymboGradientStart.opacity(0.18), AppColors.gymboGradientEnd.opacity(0.18)],
                    startPoint: .leading, endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(AppColors.accent.opacity(0.4), lineWidth: 1)
            )
            .foregroundStyle(AppColors.textPrimary)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer().frame(height: 40)
            Image(systemName: query.isEmpty ? "dumbbell" : "magnifyingglass")
                .font(.system(size: 50))
                .foregroundStyle(AppColors.textTertiary)
            Text(query.isEmpty ? "Noch keine Übungen" : "Keine Treffer")
                .font(AppTypography.headline)
            Text(query.isEmpty
                 ? "Lege deine erste Übung an."
                 : "Versuche einen anderen Suchbegriff oder lege „\(query)“ neu an.")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            createButton.padding(.horizontal, 14).padding(.top, 8)
            Spacer()
        }
    }

    // MARK: - Logic

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            exercises = try await apiClient.fetchExercises(muscleGroup: nil)
        } catch {
            self.error = error
        }
    }

    private func formatted(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 { return String(Int(value)) }
        return String(format: "%.1f", value)
    }

    private var errorBinding: Binding<Bool> {
        Binding(get: { error != nil }, set: { if !$0 { error = nil } })
    }
}
