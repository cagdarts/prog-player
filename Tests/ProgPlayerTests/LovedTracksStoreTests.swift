import Testing
import Foundation
@testable import ProgPlayer

@Suite struct UserDefaultsLovedTracksStoreTests {
    private func makeDefaults() -> UserDefaults {
        UserDefaults(suiteName: "com.cagdas.progradio.tests.\(UUID().uuidString)")!
    }

    @Test func loadReturnsEmptyWhenNothingSaved() {
        let store = UserDefaultsLovedTracksStore(defaults: makeDefaults())
        #expect(store.load() == [])
    }

    @Test func saveThenLoadRoundTrips() {
        let defaults = makeDefaults()
        let track = LovedTrack(
            id: "Rush - Nobody's Hero", artist: "Rush", title: "Nobody's Hero",
            channelID: "crimson", artworkURL: URL(string: "https://example.com/art.jpg"),
            lovedAt: Date(timeIntervalSince1970: 1_700_000_000))

        UserDefaultsLovedTracksStore(defaults: defaults).save([track])

        #expect(UserDefaultsLovedTracksStore(defaults: defaults).load() == [track])
    }

    @Test func saveOverwritesPreviousValue() {
        let defaults = makeDefaults()
        let store = UserDefaultsLovedTracksStore(defaults: defaults)
        let first = LovedTrack(
            id: "A - One", artist: "A", title: "One", channelID: "crimson",
            artworkURL: nil, lovedAt: Date(timeIntervalSince1970: 0))

        store.save([first])
        store.save([])

        #expect(store.load() == [])
    }
}
