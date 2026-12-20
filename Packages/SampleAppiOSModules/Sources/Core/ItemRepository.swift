/// Loads items for the sample feature. Concrete implementations live outside Core.
public protocol ItemRepository: Sendable {
    func fetchItems() async throws -> [Item]
}
