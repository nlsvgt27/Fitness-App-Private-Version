import SwiftUI

/// Globale Theme-Anwendung — erzwingt Dark Mode und setzt Default-Hintergründe.
struct AppThemeRoot<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .preferredColorScheme(.dark)
            .tint(AppColors.accent)
            .background(AppColors.background.ignoresSafeArea())
            .foregroundStyle(AppColors.textPrimary)
    }
}
