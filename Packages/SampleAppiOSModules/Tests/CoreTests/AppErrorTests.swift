import Testing

@testable import Core

struct AppErrorTests {
    @Test func invalidConfigurationUsesProvidedMessage() {
        let error = AppError.invalidConfiguration("Missing API_BASE_URL.")
        #expect(error.errorDescription == "Missing API_BASE_URL.")
    }

    @Test func networkUnavailableHasUserFacingMessage() {
        #expect(
            AppError.networkUnavailable.errorDescription
                == "The network is unavailable. Check your connection and try again."
        )
    }

    @Test func invalidResponseHasUserFacingMessage() {
        #expect(AppError.invalidResponse.errorDescription == "The server returned an invalid response.")
    }

    @Test func httpStatusIncludesStatusCode() {
        #expect(AppError.httpStatus(503).errorDescription == "The server returned status code 503.")
    }

    @Test func decodingFailedHasUserFacingMessage() {
        #expect(AppError.decodingFailed.errorDescription == "The server response could not be read.")
    }

    @Test func unknownHasUserFacingMessage() {
        #expect(AppError.unknown.errorDescription == "Something went wrong. Please try again.")
    }
}
