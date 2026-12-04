import Testing
import Foundation
@testable import ProgPlayer

@Suite struct ChannelTests {
    @Test func hasThreeChannelsInMockupOrder() {
        #expect(Channel.all.map(\.id) == ["crimson", "wizard", "dragon"])
        #expect(Channel.all.map(\.name) == [
            "The Crimson Hall", "The Wizard’s Forest", "The Dragon’s Tower",
        ])
    }

    @Test func statusURLPointsToRadioCoPublicAPI() {
        let crimson = Channel.all[0]
        #expect(crimson.stationID == "s1e0b382a0")
        #expect(crimson.statusURL.absoluteString
            == "https://public.radio.co/stations/s1e0b382a0/status")
    }

    @Test func streamURLsMatchPublishedDirectLinks() {
        #expect(Channel.all.map(\.streamURL.absoluteString) == [
            "https://s4.radio.co/s1e0b382a0/listen",
            "https://streamer.radio.co/s95a101d27/listen",
            "https://s4.radio.co/s141f9a810/listen",
        ])
    }
}
