import Core
import Foundation

/// `UserDefaults`-backed key-value store.
///
/// `@unchecked Sendable` is required because `UserDefaults` is thread-safe but not marked `Sendable`.
public final class UserDefaultsKeyValueStore: KeyValueStore, @unchecked Sendable {
    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public func string(forKey key: String) -> String? {
        defaults.string(forKey: key)
    }

    public func set(_ value: String?, forKey key: String) {
        defaults.set(value, forKey: key)
    }
}
