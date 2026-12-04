import AVFoundation

@MainActor
protocol AudioPlaying: AnyObject {
    func play(url: URL)
    func pause()
    func resume()
    var volume: Float { get set }
}

@MainActor
final class AudioPlayer: AudioPlaying {
    private let player = AVPlayer()

    var volume: Float {
        get { player.volume }
        set { player.volume = newValue }
    }

    func play(url: URL) {
        player.replaceCurrentItem(with: AVPlayerItem(url: url))
        player.play()
    }

    func pause() {
        player.pause()
    }

    func resume() {
        // A long-paused live stream buffer is stale; rejoin the live edge.
        if let item = player.currentItem, let url = (item.asset as? AVURLAsset)?.url {
            player.replaceCurrentItem(with: AVPlayerItem(url: url))
        }
        player.play()
    }
}
