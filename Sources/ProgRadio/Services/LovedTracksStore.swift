import Foundation

protocol LovedTracksPersisting: Sendable {
    func load() -> [LovedTrack]
    func save(_ tracks: [LovedTrack])
}

final class UserDefaultsLovedTracksStore: LovedTracksPersisting, @unchecked Sendable {
    private let defaults: UserDefaults
    private let key = "com.cagdas.progradio.lovedTracks"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> [LovedTrack] {
        guard let data = defaults.data(forKey: key),
              let tracks = try? JSONDecoder().decode([LovedTrack].self, from: data)
        else { return [] }
        return tracks
    }

    func save(_ tracks: [LovedTrack]) {
        guard let data = try? JSONEncoder().encode(tracks) else { return }
        defaults.set(data, forKey: key)
    }
}
