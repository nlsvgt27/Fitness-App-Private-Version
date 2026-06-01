import SwiftUI
import Charts

struct ProgressTabView: View {
    @State private var viewModel = ProgressTabViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let stats = viewModel.stats {
                        FitnessCard(title: "Statistik", systemImage: "chart.bar.fill") {
                            VStack(alignment: .leading, spacing: 8) {
                                statLine(label: "Workouts gesamt", value: "\(stats.totalWorkouts)")
                                statLine(label: "Letzte 7 Tage", value: "\(stats.workoutsLast7Days)")
                                statLine(label: "Letzte 30 Tage", value: "\(stats.workoutsLast30Days)")
                                statLine(label: "Gesamtvolumen", value: "\(Int(stats.totalVolumeKg)) kg")
                            }
                        }
                    }

                    if !viewModel.entries.isEmpty {
                        FitnessCard(title: "Verlauf", systemImage: "chart.line.uptrend.xyaxis") {
                            Chart {
                                ForEach(viewModel.entries.sorted(by: { $0.date < $1.date })) { entry in
                                    LineMark(
                                        x: .value("Datum", entry.date),
                                        y: .value("Minuten", entry.durationMinutes)
                                    )
                                    PointMark(
                                        x: .value("Datum", entry.date),
                                        y: .value("Minuten", entry.durationMinutes)
                                    )
                                }
                            }
                            .frame(height: 200)
                        }

                        FitnessCard(title: "Letzte Einheiten", systemImage: "clock") {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(viewModel.entries.prefix(5)) { entry in
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                                                .font(AppTypography.caption)
                                            Text("\(entry.durationMinutes) Min")
                                                .font(AppTypography.headline)
                                        }
                                        Spacer()
                                        if !entry.notes.isEmpty {
                                            Image(systemName: "note.text")
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    } else if !viewModel.isLoading {
                        ContentUnavailableView(
                            "Noch kein Fortschritt",
                            systemImage: "chart.line.uptrend.xyaxis",
                            description: Text("Logge deine erste Trainingseinheit.")
                        )
                    }
                }
                .padding()
            }
            .navigationTitle("Fortschritt")
            .overlay {
                if viewModel.isLoading && viewModel.entries.isEmpty {
                    LoadingView()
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
    private func statLine(label: String, value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(AppTypography.headline)
        }
    }
}

#Preview {
    ProgressTabView()
}
