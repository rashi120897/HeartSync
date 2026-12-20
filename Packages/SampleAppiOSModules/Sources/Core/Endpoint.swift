import Foundation

/// A typed API request. Call sites never concatenate URL strings.
public struct Endpoint: Sendable, Equatable {
    public var path: String
    public var method: HTTPMethod
    public var queryItems: [EndpointQueryItem]
    public var headers: [String: String]
    public var body: Data?

    public init(
        path: String,
        method: HTTPMethod = .get,
        queryItems: [EndpointQueryItem] = [],
        headers: [String: String] = [:],
        body: Data? = nil
    ) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
        self.headers = headers
        self.body = body
    }
}

/// A sendable query item used by `Endpoint`.
public struct EndpointQueryItem: Sendable, Equatable {
    public var name: String
    public var value: String?

    public init(name: String, value: String?) {
        self.name = name
        self.value = value
    }
}
