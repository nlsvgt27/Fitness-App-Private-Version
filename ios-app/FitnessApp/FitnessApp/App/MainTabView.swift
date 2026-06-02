import SwiftUI

enum AppTab: Int, CaseIterable, Identifiable {
    case home
    case plans
    case gymbo
    case planner
    case profile

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .plans: return "Pläne"
        case .gymbo: return "Gymbo"
        case .planner: return "Woche"
        case .profile: return "Profil"
        }
    }

    var systemImage: String {
        switch self {
        case .home: return "house.fill"
        case .plans: return "list.bullet.rectangle.fill"
        case .gymbo: return "dumbbell.fill"
        case .planner: return "calendar"
        case .profile: return "person.crop.circle.fill"
        }
    }
}

struct MainTabView: View {
    @State private var selection: AppTab = .home

    /// Geteilte ViewModels — leben über Tab-Wechsel hinaus.
    /// Sonst gehen lokale Änderungen und Chat-Verlauf verloren, wenn die
    /// Tab-Views beim Wechsel zerstört und neu instanziiert werden.
    @State private var plannerVM = PlannerViewModel()
    @State private var gymboVM = GymboViewModel()

    var body: some View {
        ZStack(alignment: .bottom) {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            GymboTabBar(selection: $selection)
        }
        .ignoresSafeArea(.keyboard)
    }

    @ViewBuilder
    private var content: some View {
        switch selection {
        case .home:    HomeView(viewModel: plannerVM)
        case .plans:   PlansHubView()
        case .gymbo:   GymboView(viewModel: gymboVM)
        case .planner: WeeklyPlannerView(viewModel: plannerVM)
        case .profile: SettingsView()
        }
    }
}

#Preview {
    AppThemeRoot { MainTabView() }
}
