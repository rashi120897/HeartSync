import Core
import Foundation

/// Networking-only representation of an item payload.
struct ItemDTO: Decodable, Sendable {
    let id: UUID
    let title: String

    func toDomain() -> Item {
        Item(id: id, title: title)
    }
}
