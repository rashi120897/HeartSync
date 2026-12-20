import Core

/// In-feature navigation destinations for Home.
public enum HomeRoute: Hashable, Sendable {
    case detail(Item)
    case browse
}
