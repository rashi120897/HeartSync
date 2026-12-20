import Core
import Foundation
import Observation

/// Owns Home screen state and user intents. Talks only to `ItemRepository`.
@MainActor
@Observable
public final class HomeViewModel {
    public private(set) var state: ViewState<[Item]> = .idle
    public var path: [HomeRoute] = []

    private let repository: any ItemRepository

    public init(repository: any ItemRepository) {
        self.repository = repository
    }

    /// Loads items for the first appearance of the screen.
    public func load() async {
        await fetchItems()
    }

    /// Reloads items after pull-to-refresh or retry.
    public func refresh() async {
        await fetchItems()
    }

    /// Records the selected item and pushes the detail route.
    public func didSelect(_ item: Item) {
        path.append(.detail(item))
    }

    private func fetchItems() async {
        state = .loading
        do {
            let items = try await repository.fetchItems()
            state = .loaded(items)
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
