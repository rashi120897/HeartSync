import Core
import Foundation
import Observation

/// Owns Browse screen state and user intents. Talks only to `CarRepository`.
@MainActor
@Observable
public final class BrowseViewModel {
    public private(set) var state: ViewState<[Car]> = .idle

    private let repository: any CarRepository

    public init(repository: any CarRepository) {
        self.repository = repository
    }

    /// Loads cars for the first appearance of the screen.
    public func load() async {
        await fetchCars()
    }

    /// Reloads cars after pull-to-refresh or retry.
    public func refresh() async {
        await fetchCars()
    }

    private func fetchCars() async {
        state = .loading
        do {
            let cars = try await repository.fetchCars()
            state = .loaded(cars)
        } catch is CancellationError {
            // The screen disappeared before the mock fetch finished.
            return
        } catch {
            state = .failed(Self.message(for: error))
        }
    }

    private static func message(for error: Error) -> String {
        if let appError = error as? AppError, let description = appError.errorDescription {
            return description
        }
        if let localizedError = error as? LocalizedError, let description = localizedError.errorDescription {
            return description
        }
        return AppError.unknown.errorDescription ?? "Something went wrong. Please try again."
    }
}
