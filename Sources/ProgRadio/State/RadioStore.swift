import Foundation
import Observation

@MainActor
@Observable
final class RadioStore {
    var channel: Channel
    var status: StationStatus?
    var isPlaying = false
    var lastError: String?
    var lovedTracks: [LovedTrack] = []

    var volume: Float {
        didSet { player.volume = volume }
    }

    @ObservationIgnored private let client: any StatusFetching
    @ObservationIgnored private let player: any AudioPlaying
    @ObservationIgnored private let lovedTracksStore: any LovedTracksPersisting
    @ObservationIgnored private var pollTask: Task<Void, Never>?
    @ObservationIgnored private var lastSelectedChannel: Channel?

    init(
        client: any StatusFetching = RadioCoClient(),
        player: any AudioPlaying = AudioPlayer(),
        lovedTracksStore: any LovedTracksPersisting = UserDefaultsLovedTracksStore()
    ) {
        self.client = client
        self.player = player
        self.lovedTracksStore = lovedTracksStore
        self.channel = Channel.all[0]
        self.volume = 0.72
        player.volume = 0.72
        self.lovedTracks = lovedTracksStore.load()
    }

    func select(_ channel: Channel) {
        self.channel = channel
        status = nil
        lastError = nil
        player.play(url: channel.streamURL)
        isPlaying = true
        lastSelectedChannel = channel
        Task { await refreshNow() }
    }

    func togglePlay() {
        if isPlaying {
            player.pause()
        } else if lastSelectedChannel == channel {
            // We've explicitly selected this channel, so resume
            player.resume()
        } else {
            // Never started: begin the selected channel's stream.
            player.play(url: channel.streamURL)
            lastSelectedChannel = channel
        }
        isPlaying.toggle()
    }

    func toggleLove(title: String, artworkURL: URL? = nil) {
        if let index = lovedTracks.firstIndex(where: { $0.id == title }) {
            lovedTracks.remove(at: index)
        } else {
            let parsed = ParsedTrack(radioCoTitle: title)
            lovedTracks.insert(
                LovedTrack(
                    id: title, artist: parsed.artist, title: parsed.title,
                    channelID: channel.id, artworkURL: artworkURL, lovedAt: Date()),
                at: 0)
        }
        lovedTracksStore.save(lovedTracks)
    }

    func isLoved(_ title: String) -> Bool {
        lovedTracks.contains { $0.id == title }
    }

    func refreshNow() async {
        let requested = channel
        do {
            let fetched = try await client.fetchStatus(for: requested)
            guard requested == channel else { return }  // user switched mid-flight
            status = fetched
            lastError = nil
        } catch {
            guard requested == channel else { return }
            lastError = "Can’t reach \(requested.name) right now — retrying."
        }
    }

    func startPolling(every seconds: TimeInterval = 20) {
        stopPolling()
        pollTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.refreshNow()
                try? await Task.sleep(for: .seconds(seconds))
            }
        }
    }

    func stopPolling() {
        pollTask?.cancel()
        pollTask = nil
    }
}
