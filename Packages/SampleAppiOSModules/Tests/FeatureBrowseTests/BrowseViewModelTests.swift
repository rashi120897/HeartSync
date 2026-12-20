import Core
import Testing

@testable import FeatureBrowse

@MainActor
struct BrowseViewModelTests {
    @Test func initialStateIsIdle() {
        let viewModel = BrowseViewModel(repository: MockCarRepository(delay: .zero))
        #expect(viewModel.state == .idle)
    }

    @Test func loadSuccessMovesToLoaded() async {
        let cars = MockCarRepository.sampleCars
        let viewModel = BrowseViewModel(
            repository: MockCarRepository(outcome: .success(cars), delay: .zero)
        )

        await viewModel.load()

        #expect(viewModel.state == .loaded(cars))
    }

    @Test func loadFailureMovesToFailedWithMappedMessage() async {
        let viewModel = BrowseViewModel(
            repository: MockCarRepository(outcome: .failure(.networkUnavailable), delay: .zero)
        )

        await viewModel.load()

        #expect(
            viewModel.state
                == .failed("The network is unavailable. Check your connection and try again.")
        )
    }

    @Test func loadEmptyListMovesToLoadedEmpty() async {
        let viewModel = BrowseViewModel(
            repository: MockCarRepository(outcome: .empty, delay: .zero)
        )

        await viewModel.load()

        #expect(viewModel.state == .loaded([]))
    }

    @Test func refreshReloadsCars() async {
        let repository = MockCarRepository(
            outcome: .success(MockCarRepository.sampleCars),
            delay: .zero
        )
        let viewModel = BrowseViewModel(repository: repository)

        await viewModel.load()
        repository.outcome = .empty
        await viewModel.refresh()

        #expect(repository.fetchCount == 2)
        #expect(viewModel.state == .loaded([]))
    }
}
