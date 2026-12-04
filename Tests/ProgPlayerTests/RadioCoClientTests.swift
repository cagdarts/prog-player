import Testing
import Foundation
@testable import ProgPlayer

/// Serves canned responses; records the last URL requested.
final class StubURLProtocol: URLProtocol {
    nonisolated(unsafe) static var statusCode = 200
    nonisolated(unsafe) static var body = Data()
    nonisolated(unsafe) static var lastURL: URL?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.lastURL = request.url
        let response = HTTPURLResponse(
            url: request.url!, statusCode: Self.statusCode,
            httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Self.body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

private func makeStubbedClient() -> RadioCoClient {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [StubURLProtocol.self]
    return RadioCoClient(session: URLSession(configuration: config))
}

@Suite(.serialized) struct RadioCoClientTests {
    @Test func fetchesAndDecodesStatusFromStationURL() async throws {
        StubURLProtocol.statusCode = 200
        StubURLProtocol.body = Data("""
        {"status":"online",
         "current_track":{"title":"Rush - Nobody's Hero"},
         "history":[{"title":"Rush - Nobody's Hero"}]}
        """.utf8)

        let status = try await makeStubbedClient().fetchStatus(for: Channel.all[0])

        #expect(status.currentTrack.title == "Rush - Nobody's Hero")
        #expect(StubURLProtocol.lastURL == Channel.all[0].statusURL)
    }

    @Test func throwsOnNon200Response() async {
        StubURLProtocol.statusCode = 503
        StubURLProtocol.body = Data()

        await #expect(throws: RadioCoError.badResponse(503)) {
            _ = try await makeStubbedClient().fetchStatus(for: Channel.all[0])
        }
    }
}
