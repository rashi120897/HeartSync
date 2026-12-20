/// Simple local key-value storage. Concrete implementations live in Persistence.
public protocol KeyValueStore: Sendable {
    func string(forKey key: String) -> String?
    func set(_ value: String?, forKey key: String)
}
