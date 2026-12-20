import Foundation

/// Build-time configuration read from Info.plist.
public struct AppEnvironment: Sendable, Equatable {
    public static let apiBaseURLKey = "API_BASE_URL"
    public static let environmentNameKey = "ENVIRONMENT_NAME"

    public let apiBaseURL: URL
    public let environmentName: String

    public init(apiBaseURL: URL, environmentName: String) {
        self.apiBaseURL = apiBaseURL
        self.environmentName = environmentName
    }

    /// Loads configuration from the given bundle, defaulting to the main bundle.
    public static func load(from bundle: Bundle = .main) throws -> AppEnvironment {
        try parse(
            apiBaseURLString: bundle.object(forInfoDictionaryKey: apiBaseURLKey) as? String,
            environmentName: bundle.object(forInfoDictionaryKey: environmentNameKey) as? String
        )
    }

    /// Parses configuration values without touching a bundle, for unit tests.
    public static func parse(apiBaseURLString: String?, environmentName: String?) throws -> AppEnvironment {
        guard let apiBaseURLString, !apiBaseURLString.isEmpty else {
            throw AppError.invalidConfiguration("Missing API_BASE_URL.")
        }
        guard let apiBaseURL = URL(string: apiBaseURLString), apiBaseURL.scheme != nil else {
            throw AppError.invalidConfiguration("Invalid API_BASE_URL.")
        }
        guard let environmentName, !environmentName.isEmpty else {
            throw AppError.invalidConfiguration("Missing ENVIRONMENT_NAME.")
        }
        return AppEnvironment(apiBaseURL: apiBaseURL, environmentName: environmentName)
    }
}
