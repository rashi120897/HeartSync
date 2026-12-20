import Core
import Foundation
import Observation

/// Decision recorded when a Discover profile leaves the stack.
public enum DiscoverAction: Sendable, Equatable {
    case pass
    case like
    case superLike
}

/// Owns Discover screen state and card intents. Talks only to `DiscoverProfileRepository`.
@MainActor
@Observable
public final class DiscoverViewModel {
    public private(set) var state: ViewState<[DiscoverProfile]> = .idle
    public private(set) var currentIndex = 0
    public private(set) var lastAction: DiscoverAction?

    private let repository: any DiscoverProfileRepository

    public init(repository: any DiscoverProfileRepository) {
        self.repository = repository
    }

    /// Profiles that are still waiting to be shown, starting with the front card.
    public var visibleProfiles: [DiscoverProfile] {
        guard case .loaded(let profiles) = state, currentIndex < profiles.count else {
            return []
        }
        return Array(profiles[currentIndex...])
    }

    /// True after every loaded profile has been passed, liked, or super liked.
    public var hasFinishedProfiles: Bool {
        guard case .loaded(let profiles) = state else {
            return false
        }
        return currentIndex >= profiles.count
    }

    /// Loads profiles for the first appearance of the screen.
    public func load() async {
        await fetchProfiles()
    }

    /// Reloads profiles after a retry.
    public func refresh() async {
        await fetchProfiles()
    }

    /// Passes on the current profile and shows the next one.
    public func didPass() {
        advance(with: .pass)
    }

    /// Likes the current profile and shows the next one.
    public func didLike() {
        advance(with: .like)
    }

    /// Super likes the current profile and shows the next one.
    public func didSuperLike() {
        advance(with: .superLike)
    }

    private func advance(with action: DiscoverAction) {
        guard case .loaded(let profiles) = state, currentIndex < profiles.count else {
            return
        }
        lastAction = action
        currentIndex += 1
    }

    private func fetchProfiles() async {
        state = .loading
        currentIndex = 0
        lastAction = nil
        do {
            let profiles = try await repository.fetchProfiles()
            state = .loaded(profiles)
        } catch is CancellationError {
            // The screen disappeared before the profile fetch finished.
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
