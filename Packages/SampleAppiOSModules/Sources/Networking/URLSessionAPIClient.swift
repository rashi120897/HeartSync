import Core
import Foundation

/// URLSession-backed `APIClient` that validates status codes and maps failures to `AppError`.
public final class URLSessionAPIClient: APIClient, Sendable {
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder

    public init(
        baseURL: URL,
        session: URLSession = .shared,
        decoder: JSONDecoder? = nil
    ) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = decoder ?? .api
    }

    public func send<Response: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> Response {
        let request = try makeRequest(for: endpoint)
        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError {
            throw map(urlError: error)
        } catch {
            throw AppError.unknown
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AppError.invalidResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            throw AppError.httpStatus(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw AppError.decodingFailed
        }
    }

    private func makeRequest(for endpoint: Endpoint) throws -> URLRequest {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw AppError.invalidConfiguration("Invalid API base URL.")
        }

        let basePath = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let endpointPath = endpoint.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let combinedPath = [basePath, endpointPath].filter { !$0.isEmpty }.joined(separator: "/")
        components.path = "/" + combinedPath

        if !endpoint.queryItems.isEmpty {
            components.queryItems = endpoint.queryItems.map {
                URLQueryItem(name: $0.name, value: $0.value)
            }
        }

        guard let url = components.url else {
            throw AppError.invalidConfiguration("Could not build a request URL.")
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.httpBody = endpoint.body
        for (header, value) in endpoint.headers {
            request.setValue(value, forHTTPHeaderField: header)
        }
        if endpoint.body != nil, request.value(forHTTPHeaderField: "Content-Type") == nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        return request
    }

    private func map(urlError: URLError) -> AppError {
        switch urlError.code {
        case .notConnectedToInternet, .networkConnectionLost, .timedOut, .cannotFindHost, .cannotConnectToHost:
            .networkUnavailable
        default:
            .unknown
        }
    }
}
