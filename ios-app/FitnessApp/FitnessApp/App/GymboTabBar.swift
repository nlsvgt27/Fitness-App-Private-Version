import SwiftUI

/// Eigene TabBar mit erhöhter, runder Gymbo-Schaltfläche in der Mitte.
struct GymboTabBar: View {
    @Binding var selection: AppTab

    private let outerTabs: [AppTab] = [.home, .plans, .planner, .profile]

    var body: some View {
        ZStack(alignment: .top) {
            // Bar-Hintergrund
            HStack(spacing: 0) {
                tabButton(.home)
                tabButton(.plans)
                Spacer().frame(width: 72) // Platz für Gymbo-Button
                tabButton(.planner)
                tabButton(.profile)
            }
            .padding(.top, 10)
            .padding(.bottom, 24)
            .background(
                AppColors.surface
                    .overlay(
                        Rectangle().fill(AppColors.divider).frame(height: 0.5),
                        alignment: .top
                    )
                    .ignoresSafeArea(edges: .bottom)
            )

            // Gymbo-Center-Button (raised)
            gymboButton
                .offset(y: -22)
        }
    }

    // MARK: - Standard Tab Button

    @ViewBuilder
    private func tabButton(_ tab: AppTab) -> some View {
        let isSelected = selection == tab
        Button {
            withAnimation(.spring(response: 0.3)) { selection = tab }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 20, weight: .semibold))
                Text(tab.title)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(isSelected ? AppColors.accent : AppColors.textSecondary)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Center Gymbo Button

    private var gymboButton: some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                selection = .gymbo
            }
        } label: {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppColors.gymboGradientStart, AppColors.gymboGradientEnd],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .shadow(color: AppColors.gymboGradientStart.opacity(0.45), radius: 14, y: 6)

                Image(systemName: "dumbbell.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .rotationEffect(.degrees(selection == .gymbo ? -8 : 0))
            }
            .overlay(
                Circle()
                    .strokeBorder(AppColors.background, lineWidth: 4)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Gymbo Chat")
    }
}

#Preview {
    @Previewable @State var sel: AppTab = .home
    ZStack {
        AppColors.background.ignoresSafeArea()
        VStack { Spacer() }
        GymboTabBar(selection: $sel)
    }
    .preferredColorScheme(.dark)
}
