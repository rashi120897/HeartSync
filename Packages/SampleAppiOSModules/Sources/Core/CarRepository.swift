/// Loads cars for the Browse feature. Concrete implementations live outside Core.
public protocol CarRepository: Sendable {
    func fetchCars() async throws -> [Car]
}
