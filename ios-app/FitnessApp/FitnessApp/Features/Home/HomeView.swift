import SwiftUI

/// Home-Tab: zeigt das Training des aktuell ausgewählten Tages.
/// Mit Pfeilen kann man durch die Tage der aktuellen Woche und in andere Wochen navigieren.
struct HomeView: View {
    /// ViewModel kommt von oben (MainTabView) damit Änderungen Tab-Wechsel überleben.
    let viewModel: PlannerViewModel
    @State private var selectedDate: Date = Date()
    @State private var navigateToDay: TrainingDay?
    @State private var showingScheduleSheet = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                weekNavigation
                dayStrip
                Divider().background(AppColors.divider)

                ScrollView {
                    VStack(spacing: 16) {
                        if viewModel.isLoading && viewModel.days.isEmpty {
                            LoadingView()
                                .frame(height: 200)
                        } else {
                            todayContent
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Heute")
            .navigationBarTitleDisplayMode(.inline)
            .screenBackground()
            .navigationDestination(item: $navigateToDay) { day in
                TrainingDayDetailView(
                    dayId: day.id,
                    onUpdate: { d in await viewModel.update(d) },
                    onDelete: { d in await viewModel.delete(d) }
                )
            }
            .sheet(isPresented: $showingScheduleSheet) {
                SchedulePickerSheet(
                    date: selectedDate,
                    templates: viewModel.workoutTemplates
                ) { template in
                    Task {
                        await viewModel.scheduleWorkout(template, on: at(hour: 18, on: selectedDate))
                    }
                } onCreateEmpty: { name in
                    Task {
                        if let new = await viewModel.createEmptyDay(on: at(hour: 18, on: selectedDate), name: name) {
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

    private var weekNavigation: some View {
        HStack {
            Button { viewModel.goPreviousWeek() } label: {
                Image(systemName: "chevron.left").padding(8)
            }
            Spacer()
            Button { viewModel.goToday(); selectedDate = Date() } label: {
                VStack(spacing: 2) {
                    Text(viewModel.weekLabel).font(AppTypography.headline)
                    Text("Aktuelle Woche").font(.caption2).foregroundStyle(AppColors.textSecondary)
                }
            }
            Spacer()
            Button { viewModel.goNextWeek() } label: {
                Image(systemName: "chevron.right").padding(8)
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .tint(AppColors.textPrimary)
    }

    private var dayStrip: some View {
        HStack(spacing: 8) {
            ForEach(viewModel.weekDays, id: \.self) { date in
                dayPill(date)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }

    private func dayPill(_ date: Date) -> some View {
        let isSelected = WeekHelpers.isSameDay(date, selectedDate)
        let hasTraining = !viewModel.days(on: date).isEmpty
        return Button {
            selectedDate = date
        } label: {
            VStack(spacing: 4) {
                Text(WeekHelpers.germanWeekday(date).uppercased())
                    .font(.system(size: 10, weight: .semibold))
                Text("\(Calendar.current.component(.day, from: date))")
                    .font(AppTypography.headline)
                Circle()
                    .fill(hasTraining ? AppColors.accent : Color.clear)
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(isSelected ? AppColors.accent.opacity(0.18) : Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(isSelected ? AppColors.accent : AppColors.divider, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .foregroundStyle(isSelected ? AppColors.accent : AppColors.textPrimary)
    }

    @ViewBuilder
    private var todayContent: some View {
        let trainings = viewModel.days(on: selectedDate)
        if trainings.isEmpty {
            VStack(spacing: 12) {
                Image(systemName: "moon.zzz")
                    .font(.system(size: 50))
                    .foregroundStyle(AppColors.textTertiary)
                Text("Kein Training geplant")
                    .font(AppTypography.headline)
                Text(formattedDay(selectedDate))
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.textSecondary)
                Button {
                    showingScheduleSheet = true
                } label: {
                    Label("Training planen", systemImage: "plus")
                        .padding(.horizontal, 18).padding(.vertical, 10)
                        .background(
                            LinearGradient(
                                colors: [AppColors.gymboGradientStart, AppColors.gymboGradientEnd],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .clipShape(Capsule())
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 40)
        } else {
            ForEach(trainings) { day in
                Button {
                    navigateToDay = day
                } label: {
                    trainingPreview(day)
                }
                .buttonStyle(.plain)
            }
            Button {
                showingScheduleSheet = true
            } label: {
                Label("Weiteres Training planen", systemImage: "plus.circle")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(AppColors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .tint(AppColors.accent)
        }
    }

    private func trainingPreview(_ day: TrainingDay) -> some View {
        FitnessCard(title: day.name.isEmpty ? "Training" : day.name, systemImage: day.completed ? "checkmark.circle.fill" : "flame.fill") {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("\(day.exercises.count) Übungen", systemImage: "list.bullet")
                    Spacer()
                    Label("\(day.exercises.reduce(0) { $0 + $1.sets.count }) Sätze", systemImage: "repeat")
                }
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textSecondary)

                if !day.exercises.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(day.exercises.prefix(3), id: \.exerciseID) { ex in
                            Text("• \(ex.name)")
                                .font(.callout)
                                .foregroundStyle(AppColors.textPrimary)
                        }
                        if day.exercises.count > 3 {
                            Text("… und \(day.exercises.count - 3) weitere")
                                .font(.caption)
                                .foregroundStyle(AppColors.textTertiary)
                        }
                    }
                }
            }
        }
    }

    private func at(hour: Int, on date: Date) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: date) ?? date
    }

    private func formattedDay(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "de_DE")
        fmt.dateFormat = "EEEE, d. MMMM"
        return fmt.string(from: date)
    }
}

/// Sheet zum Planen eines Trainings: Template wählen oder leer anlegen.
struct SchedulePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let date: Date
    let templates: [Workout]
    let onSchedule: (Workout) -> Void
    let onCreateEmpty: (String) -> Void

    @State private var emptyName: String = "Training"

    var body: some View {
        NavigationStack {
            Form {
                Section("Aus Training-Template") {
                    if templates.isEmpty {
                        Text("Keine Templates vorhanden — lege eines im Pläne-Tab an.")
                            .foregroundStyle(AppColors.textSecondary)
                    } else {
                        ForEach(templates) { tpl in
                            Button {
                                onSchedule(tpl)
                                dismiss()
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(tpl.name).foregroundStyle(AppColors.textPrimary)
                                        Text("\(tpl.exerciseIds.count) Übungen")
                                            .font(.caption)
                                            .foregroundStyle(AppColors.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "calendar.badge.plus")
                                        .foregroundStyle(AppColors.accent)
                                }
                            }
                        }
                    }
                }

                Section("Leeres Training") {
                    TextField("Name", text: $emptyName)
                    Button("Anlegen & öffnen") {
                        onCreateEmpty(emptyName)
                        dismiss()
                    }
                }
            }
            .navigationTitle("Training planen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Abbrechen") { dismiss() }
                }
            }
        }
    }
}
