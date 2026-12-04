import Foundation

protocol StatusFetching: Sendable {
    func fetchStatus(for channel: Channel) async throws -> StationStatus
}

enum RadioCoError: Error, Equatable {
    case badResponse(Int)
}

final class RadioCoClient: StatusFetching {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchStatus(for channel: Channel) async throws -> StationStatus {
        let (data, response) = try await session.data(from: channel.statusURL)
        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            throw RadioCoError.badResponse(http.statusCode)
        }
        return try StationStatus.decode(from: data)
    }
}
