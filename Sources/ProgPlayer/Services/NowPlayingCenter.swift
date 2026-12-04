import Foundation
import MediaPlayer
import AppKit

@MainActor
final class NowPlayingCenter {
    private var artworkCache: (url: URL, artwork: MPMediaItemArtwork)?
    private var attached = false

    func attach(to store: RadioStore) {
        guard !attached else { return }
        attached = true
        let commands = MPRemoteCommandCenter.shared()
        commands.playCommand.addTarget { _ in
            Task { @MainActor in
                if !store.isPlaying { store.togglePlay() }
            }
            return .success
        }
        commands.pauseCommand.addTarget { _ in
            Task { @MainActor in
                if store.isPlaying { store.togglePlay() }
            }
            return .success
        }
        commands.togglePlayPauseCommand.addTarget { _ in
            Task { @MainActor in store.togglePlay() }
            return .success
        }
    }

    func update(from store: RadioStore) async {
        var info: [String: Any] = [
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyPlaybackRate: store.isPlaying ? 1.0 : 0.0,
            MPMediaItemPropertyAlbumTitle: store.channel.name,
        ]
        if let track = store.status?.currentTrack {
            let parsed = ParsedTrack(radioCoTitle: track.title)
            info[MPMediaItemPropertyTitle] = parsed.title
            info[MPMediaItemPropertyArtist] = parsed.artist ?? "Prog Player"
            if let start = track.startTime {
                info[MPNowPlayingInfoPropertyElapsedPlaybackTime] =
                    Date().timeIntervalSince(start)
            }
            if let artwork = await artwork(for: track.artworkURLLarge) {
                info[MPMediaItemPropertyArtwork] = artwork
            }
        } else {
            info[MPMediaItemPropertyTitle] = store.channel.name
            info[MPMediaItemPropertyArtist] = "Prog Player"
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
        MPNowPlayingInfoCenter.default().playbackState =
            store.isPlaying ? .playing : .paused
    }

    private func artwork(for url: URL?) async -> MPMediaItemArtwork? {
        guard let url else { return nil }
        if let cached = artworkCache, cached.url == url { return cached.artwork }
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let image = NSImage(data: data) else { return nil }
        let artwork = MPMediaItemArtwork(boundsSize: image.size) { @Sendable _ in image }
        artworkCache = (url, artwork)
        return artwork
    }
}
