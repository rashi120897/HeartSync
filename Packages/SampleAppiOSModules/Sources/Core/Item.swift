import Foundation

/// Domain model for the sample list feature.
public struct Item: Sendable, Identifiable, Hashable {
    public let id: UUID
    public let title: String

    public init(id: UUID, title: String) {
        self.id = id
        self.title = title
    }
}
