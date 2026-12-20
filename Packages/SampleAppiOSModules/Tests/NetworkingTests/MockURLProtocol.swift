import Foundation
import os

/// Stubs URLSession traffic so Networking tests never hit the real network.
final class MockURLProtocol: URLProtocol {
    struct Stub: Sendable {
        var statusCode: Int
        var data: Data
        var error: URLError?
    }

    private static let stub = OSAllocatedUnfairLock<Stub?>(initialState: nil)

    static func setStub(_ newStub: Stub?) {
        stub.withLock { $0 = newStub }
    }

    override static func canInit(with request: URLRequest) -> Bool {
        true
    }

    override static func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        let currentStub = Self.stub.withLock { $0 }

        if let error = currentStub?.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }

        guard let currentStub, let url = request.url else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }

        let response = HTTPURLResponse(
            url: url,
            statusCode: currentStub.statusCode,
            httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "application/json"]
        )

        if let response {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: currentStub.data)
            client?.urlProtocolDidFinishLoading(self)
        } else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
        }
    }

    override func stopLoading() {}
}
