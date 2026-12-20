import Foundation

/// Domain model for a person shown on the Discover card.
public struct DiscoverProfile: Sendable, Identifiable, Hashable {
    public let id: UUID
    public let name: String
    public let age: Int
    public let headline: String
    public let mutualFriendCount: Int
    public let imageName: String

    public init(
        id: UUID,
        name: String,
        age: Int,
        headline: String,
        mutualFriendCount: Int,
        imageName: String
    ) {
        self.id = id
        self.name = name
        self.age = age
        self.headline = headline
        self.mutualFriendCount = mutualFriendCount
        self.imageName = imageName
    }
}
