import Foundation

struct StationStatus: Decodable, Equatable, Sendable {
    struct Track: Decodable, Equatable, Sendable {
        let title: String
        let startTime: Date?
        let artworkURL: URL?
        let artworkURLLarge: URL?

        enum CodingKeys: String, CodingKey {
            case title
            case startTime = "start_time"
            case artworkURL = "artwork_url"
            case artworkURLLarge = "artwork_url_large"
        }
    }

    let status: String
    let currentTrack: Track
    let history: [Track]

    enum CodingKeys: String, CodingKey {
        case status
        case currentTrack = "current_track"
        case history
    }

    static func decode(from data: Data) throws -> StationStatus {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(StationStatus.self, from: data)
    }
}

struct ParsedTrack: Equatable, Sendable {
    let artist: String?
    let title: String

    init(radioCoTitle: String) {
        let trimmed = radioCoTitle.trimmingCharacters(in: .whitespaces)
        if let range = trimmed.range(of: " - ") {
            artist = String(trimmed[..<range.lowerBound])
                .trimmingCharacters(in: .whitespaces)
            title = String(trimmed[range.upperBound...])
                .trimmingCharacters(in: .whitespaces)
        } else {
            artist = nil
            title = trimmed
        }
    }
}
