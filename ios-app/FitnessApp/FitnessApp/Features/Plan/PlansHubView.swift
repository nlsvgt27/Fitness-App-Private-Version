import SwiftUI

/// Pläne-Tab: Hub für Übungen, Training-Templates, Trainingspläne.
/// Alle Navigations-Destinations sind hier am Root registriert, damit verschachtelte
/// Listen verlässlich pushen können (sonst SwiftUI-Bug mit nested navigationDestinations).
struct PlansHubView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Bibliothek") {
                    NavigationLink(value: PlansHub.exercises) {
                        Label("Übungen", systemImage: "dumbbell")
                    }
                    NavigationLink(value: PlansHub.templates) {
                        Label("Training-Templates", systemImage: "list.bullet.rectangle")
                    }
                }

                Section("Wochenpläne") {
                    NavigationLink(value: PlansHub.plans) {
                        Label("Trainingspläne", systemImage: "calendar.badge.clock")
                    }
                }

                Section {
                    Text("Templates legst du hier an. Im Wochenplaner-Tab kannst du sie dann konkreten Tagen zuweisen.")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppColors.background)
            .navigationTitle("Pläne")
            .screenBackground()
            .navigationDestination(for: PlansHub.self) { dest in
                switch dest {
                case .exercises: ExerciseListView()
                case .templates: WorkoutListView()
                case .plans:     PlanListView()
                }
            }
            .navigationDestination(for: Exercise.self) { ExerciseDetailView(exercise: $0) }
            .navigationDestination(for: Workout.self) { WorkoutDetailView(workout: $0) }
            .navigationDestination(for: FitnessPlan.self) { PlanDetailView(plan: $0) }
            .navigationDestination(for: NavigateToPlayer.self) { nav in
                WorkoutPlayerView(workout: nav.workout)
            }
        }
    }
}

#Preview {
    AppThemeRoot { PlansHubView() }
}
