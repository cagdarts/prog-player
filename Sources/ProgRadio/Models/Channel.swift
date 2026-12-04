import Foundation

struct Channel: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let stationID: String
    let streamURL: URL
    let accentHex: UInt32
    let monogram: String

    var statusURL: URL {
        URL(string: "https://public.radio.co/stations/\(stationID)/status")!
    }

    static let all: [Channel] = [
        Channel(
            id: "crimson",
            name: "The Crimson Hall",
            stationID: "s1e0b382a0",
            streamURL: URL(string: "https://s4.radio.co/s1e0b382a0/listen")!,
            accentHex: 0xC8102E,
            monogram: "C"
        ),
        Channel(
            id: "wizard",
            name: "The Wizard’s Forest",
            stationID: "s95a101d27",
            streamURL: URL(string: "https://streamer.radio.co/s95a101d27/listen")!,
            accentHex: 0x3F7A35,
            monogram: "W"
        ),
        Channel(
            id: "dragon",
            name: "The Dragon’s Tower",
            stationID: "s141f9a810",
            streamURL: URL(string: "https://s4.radio.co/s141f9a810/listen")!,
            accentHex: 0x6A4FA3,
            monogram: "D"
        ),
    ]
}
