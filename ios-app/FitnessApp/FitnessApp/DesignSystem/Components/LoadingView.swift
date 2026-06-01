import SwiftUI

struct LoadingView: View {
    let text: String

    init(_ text: String = "Lädt…") {
        self.text = text
    }

    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text(text)
                .font(AppTypography.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    LoadingView("Daten werden geladen…")
}
