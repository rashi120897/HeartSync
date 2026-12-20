import Core

/// Loads items from the remote API and maps DTOs to domain models.
public struct RemoteItemRepository: ItemRepository {
    private let client: any APIClient

    public init(client: any APIClient) {
        self.client = client
    }

    public func fetchItems() async throws -> [Item] {
        let dtos: [ItemDTO] = try await client.send(Endpoint(path: "items"))
        return dtos.map { $0.toDomain() }
    }
}
