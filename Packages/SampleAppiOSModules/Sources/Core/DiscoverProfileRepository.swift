/// Loads profiles for the Discover screen. Concrete implementations live outside Core.
public protocol DiscoverProfileRepository: Sendable {
    func fetchProfiles() async throws -> [DiscoverProfile]
}
