import Foundation

/// Domain errors shared across modules. Views never inspect these directly.
public enum AppError: Error, Equatable, Sendable {
    case invalidConfiguration(String)
    case networkUnavailable
    case invalidResponse
    case httpStatus(Int)
    case decodingFailed
    case unknown
}

extension AppError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .invalidConfiguration(let message):
            message
        case .networkUnavailable:
            "The network is unavailable. Check your connection and try again."
        case .invalidResponse:
            "The server returned an invalid response."
        case .httpStatus(let statusCode):
            "The server returned status code \(statusCode)."
        case .decodingFailed:
            "The server response could not be read."
        case .unknown:
            "Something went wrong. Please try again."
        }
    }
}
