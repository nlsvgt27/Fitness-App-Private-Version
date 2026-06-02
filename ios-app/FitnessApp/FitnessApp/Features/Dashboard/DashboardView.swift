import SwiftUI

struct DashboardView: View {
    @State private var viewModel = DashboardViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let stats = viewModel.stats {
                        FitnessCard(title: "Diese Woche", systemImage: "flame.fill") {
                            HStack {
                                statBlock(value: "\(stats.workoutsLast7Days)", label: "Trainings")
                                Divider().frame(height: 40)
                                statBlock(value: "\(stats.totalDurationMinutes) Min", label: "Gesamt")
                                Divider().frame(height: 40)
                                statBlock(value: "\(stats.workoutsLast30Days)", label: "30 Tage")
                            }
                        }
                    }

                    FitnessCard(title: "Aktive Pläne", systemImage: "list.bullet.rectangle") {
                        if viewModel.plans.isEmpty {
                            Text("Noch keine Pläne erstellt.")
                                .font(AppTypography.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(viewModel.plans.prefix(3)) { plan in
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text(plan.name).font(AppTypography.headline)
                                            Text(plan.goal.displayName)
                                                .font(AppTypography.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Text("\(plan.daysPerWeek)x/Woche")
                                            .font(AppTypography.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .screenBackground()
            .overlay {
                if viewModel.isLoading && viewModel.plans.isEmpty {
                    LoadingView("Dashboard wird geladen…")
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
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.error != nil },
            set: { if !$0 { viewModel.error = nil } }
        )
    }

    private func statBlock(value: String, label: String) -> some View {
        VStack {
            Text(value).font(AppTypography.title)
            Text(label).font(AppTypography.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    DashboardView()
}
