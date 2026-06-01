import SwiftUI

struct ProgressBar: View {
    let value: Double // 0...1

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(AppColors.cardBackground)
                Capsule()
                    .fill(AppColors.accent)
                    .frame(width: proxy.size.width * min(max(value, 0), 1))
            }
        }
        .frame(height: 8)
    }
}
