import Foundation

struct LovedTrack: Identifiable, Equatable, Codable, Sendable {
    let id: String
    let artist: String?
    let title: String
    let channelID: String
    let artworkURL: URL?
    let lovedAt: Date
}
