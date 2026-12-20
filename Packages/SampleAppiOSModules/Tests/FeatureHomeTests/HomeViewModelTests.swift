import Core
import Testing

@testable import FeatureHome

@MainActor
struct HomeViewModelTests {
    @Test func initialStateIsIdle() {
        let viewModel = HomeViewModel(repository: MockItemRepository())
        #expect(viewModel.state == .idle)
    }

    @Test func loadSuccessMovesToLoaded() async {
        let items = MockItemRepository.sampleItems
        let viewModel = HomeViewModel(repository: MockItemRepository(outcome: .success(items)))

        await viewModel.load()

        #expect(viewModel.state == .loaded(items))
    }

    @Test func loadFailureMovesToFailedWithMappedMessage() async {
        let viewModel = HomeViewModel(
            repository: MockItemRepository(outcome: .failure(.networkUnavailable))
        )

        await viewModel.load()

        #expect(
            viewModel.state
                == .failed("The network is unavailable. Check your connection and try again.")
        )
    }

    @Test func loadEmptyListMovesToLoadedEmpty() async {
        let viewModel = HomeViewModel(repository: MockItemRepository(outcome: .empty))

        await viewModel.load()

        #expect(viewModel.state == .loaded([]))
    }

    @Test func refreshReloadsItems() async {
        let repository = MockItemRepository(outcome: .success(MockItemRepository.sampleItems))
        let viewModel = HomeViewModel(repository: repository)

        await viewModel.load()
        repository.outcome = .empty
        await viewModel.refresh()

        #expect(repository.fetchCount == 2)
        #expect(viewModel.state == .loaded([]))
    }

    @Test func didSelectAppendsDetailRoute() {
        let item = MockItemRepository.sampleItems[0]
        let viewModel = HomeViewModel(repository: MockItemRepository())

        viewModel.didSelect(item)

        #expect(viewModel.path == [.detail(item)])
    }
}
