import Core
import Foundation

/// In-memory repository for previews, tests, and the Discover mock profiles.
public final class MockDiscoverProfileRepository: DiscoverProfileRepository, @unchecked Sendable {
    // `@unchecked Sendable` is safe here because mutable state is only touched from tests, previews, or the main actor.
    public enum Outcome: Sendable {
        case success([DiscoverProfile])
        case failure(AppError)
        case empty
    }

    public var outcome: Outcome
    public private(set) var fetchCount = 0
    private let delay: Duration

    public init(
        outcome: Outcome = .success(MockDiscoverProfileRepository.sampleProfiles),
        delay: Duration = .milliseconds(250)
    ) {
        self.outcome = outcome
        self.delay = delay
    }

    public func fetchProfiles() async throws -> [DiscoverProfile] {
        fetchCount += 1
        if delay > .zero {
            try await Task.sleep(for: delay)
        }
        switch outcome {
        case .success(let profiles):
            return profiles
        case .failure(let error):
            throw error
        case .empty:
            return []
        }
    }

    public static let sampleProfiles: [DiscoverProfile] = [
        DiscoverProfile(
            id: UUID(uuidString: "AAAAAAAA-1111-2222-3333-444444444444") ?? UUID(),
            name: "Kyle",
            age: 26,
            headline: "Office Manager @Airbnb",
            mutualFriendCount: 3,
            imageName: "discover-kyle"
        ),
        DiscoverProfile(
            id: UUID(uuidString: "BBBBBBBB-1111-2222-3333-444444444444") ?? UUID(),
            name: "Maya",
            age: 28,
            headline: "Product Designer @Spotify",
            mutualFriendCount: 5,
            imageName: "discover-maya"
        ),
        DiscoverProfile(
            id: UUID(uuidString: "CCCCCCCC-1111-2222-3333-444444444444") ?? UUID(),
            name: "Jordan",
            age: 24,
            headline: "Software Engineer @Notion",
            mutualFriendCount: 2,
            imageName: "discover-jordan"
        ),
        DiscoverProfile(
            id: UUID(uuidString: "DDDDDDDD-1111-2222-3333-444444444444") ?? UUID(),
            name: "Sam",
            age: 30,
            headline: "Architect @Studio",
            mutualFriendCount: 1,
            imageName: "discover-sam"
        ),
    ]
}

/// Preview repository that stays in the loading state.
struct HangingDiscoverProfileRepository: DiscoverProfileRepository {
    func fetchProfiles() async throws -> [DiscoverProfile] {
        try await Task.sleep(for: .seconds(60 * 60))
        return []
    }
}
