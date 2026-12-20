import Foundation

/// Domain model for a rentable car on the Browse screen.
public struct Car: Sendable, Identifiable, Hashable {
    public let id: UUID
    public let name: String
    public let dailyRateEuros: Int
    public let category: String
    public let transmission: Transmission
    public let hasAirConditioning: Bool
    public let imageName: String

    public init(
        id: UUID,
        name: String,
        dailyRateEuros: Int,
        category: String,
        transmission: Transmission,
        hasAirConditioning: Bool,
        imageName: String
    ) {
        self.id = id
        self.name = name
        self.dailyRateEuros = dailyRateEuros
        self.category = category
        self.transmission = transmission
        self.hasAirConditioning = hasAirConditioning
        self.imageName = imageName
    }
}

/// Transmission type shown on a car card.
public enum Transmission: String, Sendable, Hashable {
    case automatic
    case manual
}
