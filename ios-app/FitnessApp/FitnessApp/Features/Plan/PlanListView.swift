import SwiftUI

struct PlanListView: View {
    @State private var viewModel = PlanViewModel()
    @State private var showingEditor = false

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.plans.isEmpty {
                    LoadingView("Pläne werden geladen…")
                } else if viewModel.plans.isEmpty {
                    ContentUnavailableView(
                        "Keine Pläne",
                        systemImage: "list.bullet.rectangle",
                        description: Text("Erstelle deinen ersten Fitnessplan.")
                    )
                } else {
                    List {
                        ForEach(viewModel.plans) { plan in
                            NavigationLink(value: plan) {
                                planRow(plan)
                            }
                        }
                        .onDelete { indexSet in
                            Task {
                                for index in indexSet {
                                    await viewModel.deletePlan(viewModel.plans[index])
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Pläne")
            .navigationDestination(for: FitnessPlan.self) { plan in
                PlanDetailView(plan: plan)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingEditor) {
                PlanEditorView { name, goal, days in
                    await viewModel.createPlan(name: name, goal: goal, daysPerWeek: days)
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

    @ViewBuilder
    private func planRow(_ plan: FitnessPlan) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(plan.name).font(AppTypography.headline)
            HStack(spacing: 8) {
                Label(plan.goal.displayName, systemImage: "target")
                Label("\(plan.daysPerWeek)x/Woche", systemImage: "calendar")
            }
            .font(AppTypography.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    PlanListView()
}
