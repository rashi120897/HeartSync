import Core
import Foundation

/// In-memory repository for previews and tests. Never hits the network.
public final class MockItemRepository: ItemRepository, @unchecked Sendable {
    // `@unchecked Sendable` is safe here because mutable state is only touched from tests, previews, or the main actor.
    public enum Outcome: Sendable {
        case success([Item])
        case failure(AppError)
        case empty
    }

    public var outcome: Outcome
    public private(set) var fetchCount = 0

    public init(outcome: Outcome = .success(MockItemRepository.sampleItems)) {
        self.outcome = outcome
    }

    public func fetchItems() async throws -> [Item] {
        fetchCount += 1
        switch outcome {
        case .success(let items):
            return items
        case .failure(let error):
            throw error
        case .empty:
            return []
        }
    }

    public static let sampleItems: [Item] = [
        Item(id: UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE") ?? UUID(), title: "Desk"),
        Item(id: UUID(uuidString: "FFFFFFFF-BBBB-CCCC-DDDD-EEEEEEEEEEEE") ?? UUID(), title: "Lamp"),
    ]
}

/// Preview repository that stays in the loading state.
struct HangingItemRepository: ItemRepository {
    func fetchItems() async throws -> [Item] {
        try await Task.sleep(for: .seconds(60 * 60))
        return []
    }
}
