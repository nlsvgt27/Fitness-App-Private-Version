import SwiftUI

/// Wochenplaner-Tab: sieben Tage einer Woche auf einen Blick mit geplanten Trainings.
struct WeeklyPlannerView: View {
    /// ViewModel kommt von oben (MainTabView) damit Änderungen Tab-Wechsel überleben.
    let viewModel: PlannerViewModel
    @State private var navigateToDay: TrainingDay?
    @State private var schedulingFor: PlannerScheduleTarget?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    weekHeader

                    ForEach(viewModel.weekDays, id: \.self) { date in
                        dayCard(date)
                    }
                }
                .padding()
            }
            .navigationTitle("Wochenplaner")
            .navigationBarTitleDisplayMode(.inline)
            .screenBackground()
            .navigationDestination(item: $navigateToDay) { day in
                TrainingDayDetailView(
                    dayId: day.id,
                    onUpdate: { d in await viewModel.update(d) },
                    onDelete: { d in await viewModel.delete(d) }
                )
            }
            .sheet(item: $schedulingFor) { target in
                SchedulePickerSheet(
                    date: target.date,
                    templates: viewModel.workoutTemplates
                ) { template in
                    Task { await viewModel.scheduleWorkout(template, on: at(hour: 18, on: target.date)) }
                } onCreateEmpty: { name in
                    Task {
                        if let new = await viewModel.createEmptyDay(on: at(hour: 18, on: target.date), name: name) {
                            navigateToDay = new
                        }
                    }
                }
            }
            .alert("Fehler", isPresented: errorBinding) {
                Button("OK") { viewModel.error = nil }
            } message: {
                Text(viewModel.error?.localizedDescription ?? "")
            }
            // Bei jedem Tab-Wechsel refreshen, damit Gymbo-Änderungen (z.B.
            // ein per Chat geplantes Training) sofort sichtbar werden.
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

    private var weekHeader: some View {
        HStack {
            Button { viewModel.goPreviousWeek() } label: {
                Image(systemName: "chevron.left").padding(8)
            }
            Spacer()
            Button { viewModel.goToday() } label: {
                Text(viewModel.weekLabel).font(AppTypography.headline)
            }
            Spacer()
            Button { viewModel.goNextWeek() } label: {
                Image(systemName: "chevron.right").padding(8)
            }
        }
        .tint(AppColors.textPrimary)
    }

    private func dayCard(_ date: Date) -> some View {
        let trainings = viewModel.days(on: date)
        let isToday = WeekHelpers.isSameDay(date, Date())

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 0) {
                    Text(WeekHelpers.germanWeekday(date) + (isToday ? " · Heute" : ""))
                        .font(AppTypography.caption)
                        .foregroundStyle(isToday ? AppColors.accent : AppColors.textSecondary)
                    Text(WeekHelpers.germanShortDate(date))
                        .font(AppTypography.headline)
                }
                Spacer()
                Button {
                    schedulingFor = PlannerScheduleTarget(date: date)
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(AppColors.accent)
                }
            }

            if trainings.isEmpty {
                Text("Frei")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.textTertiary)
                    .padding(.vertical, 4)
            } else {
                ForEach(trainings) { day in
                    Button { navigateToDay = day } label: { trainingRow(day) }
                        .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .background(AppColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(isToday ? AppColors.accent.opacity(0.4) : AppColors.divider, lineWidth: 0.5)
        )
    }

    private func trainingRow(_ day: TrainingDay) -> some View {
        HStack {
            Image(systemName: day.completed ? "checkmark.circle.fill" : "flame.fill")
                .foregroundStyle(day.completed ? AppColors.success : AppColors.accent)
            VStack(alignment: .leading) {
                Text(day.name.isEmpty ? "Training" : day.name)
                    .foregroundStyle(AppColors.textPrimary)
                Text("\(day.exercises.count) Übungen · \(day.exercises.reduce(0) { $0 + $1.sets.count }) Sätze")
                    .font(.caption)
                    .foregroundStyle(AppColors.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(AppColors.textTertiary)
                .font(.caption)
        }
        .padding(.vertical, 6)
    }

    private func at(hour: Int, on date: Date) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: date) ?? date
    }
}

/// Wrapper, der einen Datum für `.sheet(item:)` Identifiable macht — sauberer als
/// Date retroaktiv konformieren zu lassen.
struct PlannerScheduleTarget: Identifiable, Hashable {
    let date: Date
    var id: TimeInterval { date.timeIntervalSince1970 }
}
