import Testing
import Foundation
@testable import ProgPlayer

@MainActor
final class FakePlayer: AudioPlaying {
    var volume: Float = 1.0
    var playedURLs: [URL] = []
    var pauseCount = 0
    var resumeCount = 0

    func play(url: URL) { playedURLs.append(url) }
    func pause() { pauseCount += 1 }
    func resume() { resumeCount += 1 }
}

struct FakeClient: StatusFetching {
    var result: StationStatus?

    func fetchStatus(for channel: Channel) async throws -> StationStatus {
        guard let result else { throw RadioCoError.badResponse(500) }
        return result
    }
}

final class FakeLovedTracksStore: LovedTracksPersisting, @unchecked Sendable {
    var loaded: [LovedTrack]
    var saved: [[LovedTrack]] = []

    init(loaded: [LovedTrack] = []) { self.loaded = loaded }

    func load() -> [LovedTrack] { loaded }
    func save(_ tracks: [LovedTrack]) { saved.append(tracks) }
}

private func makeStatus(title: String) throws -> StationStatus {
    try StationStatus.decode(from: Data("""
    {"status":"online",
     "current_track":{"title":"\(title)"},
     "history":[{"title":"\(title)"}]}
    """.utf8))
}

@Suite @MainActor struct RadioStoreTests {
    @Test func selectingChannelStartsItsStream() async throws {
        let player = FakePlayer()
        let store = RadioStore(
            client: FakeClient(result: try makeStatus(title: "Camel - Ice")),
            player: player)

        store.select(Channel.all[1])
        await store.refreshNow()

        #expect(store.channel.id == "wizard")
        #expect(player.playedURLs == [Channel.all[1].streamURL])
        #expect(store.isPlaying)
        #expect(store.status?.currentTrack.title == "Camel - Ice")
    }

    @Test func togglePlayPausesAndRejoins() async throws {
        let player = FakePlayer()
        let store = RadioStore(
            client: FakeClient(result: try makeStatus(title: "Camel - Ice")),
            player: player)
        store.select(Channel.all[0])

        store.togglePlay()
        #expect(player.pauseCount == 1)
        #expect(!store.isPlaying)

        store.togglePlay()
        #expect(player.resumeCount == 1)
        #expect(store.isPlaying)
    }

    @Test func fetchFailureSetsErrorAndKeepsLastStatus() async throws {
        let store = RadioStore(client: FakeClient(result: nil), player: FakePlayer())
        store.select(Channel.all[0])

        await store.refreshNow()

        #expect(store.lastError != nil)
        #expect(store.status == nil)
    }

    @Test func toggleLoveAddsThenRemovesTrack() {
        let persistence = FakeLovedTracksStore()
        let store = RadioStore(
            client: FakeClient(result: nil), player: FakePlayer(), lovedTracksStore: persistence)
        store.select(Channel.all[1])  // wizard

        store.toggleLove(
            title: "Rush - Nobody's Hero",
            artworkURL: URL(string: "https://example.com/art.jpg"))

        #expect(store.isLoved("Rush - Nobody's Hero"))
        let track = store.lovedTracks[0]
        #expect(track.artist == "Rush")
        #expect(track.title == "Nobody's Hero")
        #expect(track.channelID == "wizard")
        #expect(track.artworkURL == URL(string: "https://example.com/art.jpg"))
        #expect(persistence.saved.last == store.lovedTracks)

        store.toggleLove(title: "Rush - Nobody's Hero")

        #expect(!store.isLoved("Rush - Nobody's Hero"))
        #expect(persistence.saved.last == [])
    }

    @Test func newestLovedTrackIsFirst() {
        let store = RadioStore(
            client: FakeClient(result: nil), player: FakePlayer(),
            lovedTracksStore: FakeLovedTracksStore())

        store.toggleLove(title: "A - One")
        store.toggleLove(title: "B - Two")

        #expect(store.lovedTracks.map(\.id) == ["B - Two", "A - One"])
    }

    @Test func loadsPersistedTracksOnInit() {
        let existing = LovedTrack(
            id: "C - Three", artist: "C", title: "Three", channelID: "dragon",
            artworkURL: nil, lovedAt: Date(timeIntervalSince1970: 0))
        let persistence = FakeLovedTracksStore(loaded: [existing])

        let store = RadioStore(
            client: FakeClient(result: nil), player: FakePlayer(), lovedTracksStore: persistence)

        #expect(store.lovedTracks == [existing])
    }

    @Test func volumeForwardsToPlayer() {
        let player = FakePlayer()
        let store = RadioStore(client: FakeClient(result: nil), player: player)

        store.volume = 0.4
        #expect(player.volume == 0.4)
    }

    @Test func togglePlayWithoutSelectResumesAfterPause() {
        let player = FakePlayer()
        let store = RadioStore(client: FakeClient(result: nil), player: player)

        store.togglePlay()   // never started: begins default channel stream
        #expect(player.playedURLs == [Channel.all[0].streamURL])

        store.togglePlay()   // pause
        store.togglePlay()   // must resume, not restart
        #expect(player.resumeCount == 1)
        #expect(player.playedURLs.count == 1)
    }
}
