/// Sends typed endpoints and decodes JSON responses into domain-safe values.
public protocol APIClient: Sendable {
    func send<Response: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> Response
}
