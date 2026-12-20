/// Secure token storage. Concrete implementations live in Persistence.
public protocol KeychainStore: Sendable {
    func token(forAccount account: String) throws -> String?
    func setToken(_ token: String, forAccount account: String) throws
    func deleteToken(forAccount account: String) throws
}
