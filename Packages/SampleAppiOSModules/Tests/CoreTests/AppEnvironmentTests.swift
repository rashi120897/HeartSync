import Foundation
import Testing

@testable import Core

struct AppEnvironmentTests {
    @Test func parseSucceedsWithValidValues() throws {
        let environment = try AppEnvironment.parse(
            apiBaseURLString: "https://api.example.com",
            environmentName: "Debug"
        )

        #expect(environment.apiBaseURL == URL(string: "https://api.example.com"))
        #expect(environment.environmentName == "Debug")
    }

    @Test func parseFailsWhenBaseURLIsMissing() {
        #expect(throws: AppError.invalidConfiguration("Missing API_BASE_URL.")) {
            try AppEnvironment.parse(apiBaseURLString: nil, environmentName: "Debug")
        }
    }

    @Test func parseFailsWhenBaseURLIsInvalid() {
        #expect(throws: AppError.invalidConfiguration("Invalid API_BASE_URL.")) {
            try AppEnvironment.parse(apiBaseURLString: "not a url", environmentName: "Debug")
        }
    }

    @Test func parseFailsWhenEnvironmentNameIsMissing() {
        #expect(throws: AppError.invalidConfiguration("Missing ENVIRONMENT_NAME.")) {
            try AppEnvironment.parse(apiBaseURLString: "https://api.example.com", environmentName: "")
        }
    }
}
