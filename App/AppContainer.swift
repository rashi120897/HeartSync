import Core
import FeatureBrowse
import FeatureDiscover
import FeatureHome
import Foundation
import Networking

/// Composition root. Creates concrete services and exposes feature factories.
@MainActor
final class AppContainer {
    let environment: AppEnvironment
    let appVersion: String

    private let itemRepository: any ItemRepository
    private let carRepository: any CarRepository
    private let discoverProfileRepository: any DiscoverProfileRepository

    init(
        environment: AppEnvironment,
        itemRepository: any ItemRepository,
        carRepository: any CarRepository,
        discoverProfileRepository: any DiscoverProfileRepository,
        appVersion: String
    ) {
        self.environment = environment
        self.itemRepository = itemRepository
        self.carRepository = carRepository
        self.discoverProfileRepository = discoverProfileRepository
        self.appVersion = appVersion
    }

    /// Builds the live container, or a mock-backed container when `-useMockData` is present.
    static func make(
        arguments: [String] = ProcessInfo.processInfo.arguments,
        bundle: Bundle = .main
    ) -> AppContainer {
        let environment: AppEnvironment
        do {
            environment = try AppEnvironment.load(from: bundle)
        } catch {
            environment = AppEnvironment(
                apiBaseURL: URL(fileURLWithPath: "/"),
                environmentName: "Unknown"
            )
        }

        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
        let repository: any ItemRepository
        if arguments.contains("-useMockData") {
            repository = MockItemRepository()
        } else {
            let client = URLSessionAPIClient(baseURL: environment.apiBaseURL)
            repository = RemoteItemRepository(client: client)
        }

        return AppContainer(
            environment: environment,
            itemRepository: repository,
            carRepository: MockCarRepository(),
            discoverProfileRepository: MockDiscoverProfileRepository(),
            appVersion: version
        )
    }

    func makeItemRepository() -> any ItemRepository {
        itemRepository
    }

    func makeCarRepository() -> any CarRepository {
        carRepository
    }

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(repository: itemRepository)
    }

    func makeDiscoverView() -> DiscoverView {
        DiscoverView(repository: discoverProfileRepository)
    }

    func makeBrowseView() -> BrowseView {
        BrowseView(repository: carRepository)
    }

    func makeHomeView() -> HomeView<BrowseView> {
        HomeView(repository: itemRepository) {
            makeBrowseView()
        }
    }
}
