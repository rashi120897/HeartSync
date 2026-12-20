import Core
import Foundation

/// In-memory repository for previews, tests, and the Browse mock data call.
public final class MockCarRepository: CarRepository, @unchecked Sendable {
    // `@unchecked Sendable` is safe here because mutable state is only touched from tests, previews, or the main actor.
    public enum Outcome: Sendable {
        case success([Car])
        case failure(AppError)
        case empty
    }

    public var outcome: Outcome
    public private(set) var fetchCount = 0
    private let delay: Duration

    public init(
        outcome: Outcome = .success(MockCarRepository.sampleCars),
        delay: Duration = .milliseconds(250)
    ) {
        self.outcome = outcome
        self.delay = delay
    }

    public func fetchCars() async throws -> [Car] {
        fetchCount += 1
        if delay > .zero {
            try await Task.sleep(for: delay)
        }
        switch outcome {
        case .success(let cars):
            return cars
        case .failure(let error):
            throw error
        case .empty:
            return []
        }
    }

    public static let sampleCars: [Car] = [
        Car(
            id: UUID(uuidString: "11111111-BBBB-CCCC-DDDD-EEEEEEEEEEEE") ?? UUID(),
            name: "BMW 5 Series",
            dailyRateEuros: 76,
            category: "Luxury",
            transmission: .automatic,
            hasAirConditioning: true,
            imageName: "bmw-5-series"
        ),
        Car(
            id: UUID(uuidString: "22222222-BBBB-CCCC-DDDD-EEEEEEEEEEEE") ?? UUID(),
            name: "Ford KA",
            dailyRateEuros: 44,
            category: "Luxury",
            transmission: .automatic,
            hasAirConditioning: true,
            imageName: "ford-ka"
        ),
        Car(
            id: UUID(uuidString: "33333333-BBBB-CCCC-DDDD-EEEEEEEEEEEE") ?? UUID(),
            name: "Smart",
            dailyRateEuros: 39,
            category: "Mini",
            transmission: .manual,
            hasAirConditioning: true,
            imageName: "smart"
        ),
    ]
}

/// Preview repository that stays in the loading state.
struct HangingCarRepository: CarRepository {
    func fetchCars() async throws -> [Car] {
        try await Task.sleep(for: .seconds(60 * 60))
        return []
    }
}
