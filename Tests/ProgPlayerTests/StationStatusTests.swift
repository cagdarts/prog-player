import Testing
import Foundation
@testable import ProgPlayer

// Trimmed real response captured from public.radio.co on 2026-07-07.
private let fixture = Data("""
{
  "status": "online",
  "source": {"type": "automated", "collaborator": null, "relay": null},
  "collaborators": [],
  "relays": [],
  "current_track": {
    "title": "Gentle Giant - So Sincere",
    "start_time": "2026-07-07T06:41:42+00:00",
    "artwork_url": "https://images.radio.co/album_art/s95a101d27/31912794.100.jpg",
    "artwork_url_large": "https://images.radio.co/album_art/s95a101d27/31912794.600.jpg"
  },
  "history": [
    {"title": "Gentle Giant - So Sincere"},
    {"title": "Musical Ear Syndrome - Fear Of Flying"},
    {"title": "Emerson, Lake & Palmer - The Only Way (Hymn) / Infinite Space"}
  ]
}
""".utf8)

@Suite struct StationStatusTests {
    @Test func decodesRealAPIResponse() throws {
        let status = try StationStatus.decode(from: fixture)
        #expect(status.status == "online")
        #expect(status.currentTrack.title == "Gentle Giant - So Sincere")
        #expect(status.currentTrack.artworkURLLarge?.absoluteString
            == "https://images.radio.co/album_art/s95a101d27/31912794.600.jpg")
        #expect(status.currentTrack.startTime != nil)
        #expect(status.history.count == 3)
        // History entries carry only a title.
        #expect(status.history[1].title == "Musical Ear Syndrome - Fear Of Flying")
        #expect(status.history[1].startTime == nil)
    }

    @Test func parsesArtistAndTitleOnFirstDash() {
        let parsed = ParsedTrack(radioCoTitle: "Gentle Giant - So Sincere")
        #expect(parsed.artist == "Gentle Giant")
        #expect(parsed.title == "So Sincere")
    }

    @Test func keepsLaterDashesInsideTitle() {
        let parsed = ParsedTrack(radioCoTitle: "Fish - Plague of Ghosts: v) Raingod - Dancing")
        #expect(parsed.artist == "Fish")
        #expect(parsed.title == "Plague of Ghosts: v) Raingod - Dancing")
    }

    @Test func handlesTitleWithoutArtistSeparator() {
        let parsed = ParsedTrack(radioCoTitle: "Station Ident")
        #expect(parsed.artist == nil)
        #expect(parsed.title == "Station Ident")
    }
}
