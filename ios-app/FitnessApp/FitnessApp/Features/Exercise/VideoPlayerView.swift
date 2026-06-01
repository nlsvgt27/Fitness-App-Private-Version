import SwiftUI
import AVKit

struct VideoPlayerView: View {
    let url: URL
    @State private var player: AVPlayer?

    var body: some View {
        Group {
            if let player {
                VideoPlayer(player: player)
                    .onDisappear { player.pause() }
            } else {
                ProgressView("Video wird geladen…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task {
            player = AVPlayer(url: url)
        }
    }
}
