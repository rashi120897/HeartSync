import Core
import Testing

@testable import FeatureDiscover

@MainActor
struct DiscoverViewModelTests {
    @Test func initialStateIsIdle() {
        let viewModel = DiscoverViewModel(repository: MockDiscoverProfileRepository(delay: .zero))
        #expect(viewModel.state == .idle)
        #expect(viewModel.currentIndex == 0)
        #expect(viewModel.lastAction == nil)
    }

    @Test func loadSuccessMovesToLoaded() async {
        let profiles = MockDiscoverProfileRepository.sampleProfiles
        let viewModel = DiscoverViewModel(
            repository: MockDiscoverProfileRepository(outcome: .success(profiles), delay: .zero)
        )

        await viewModel.load()

        #expect(viewModel.state == .loaded(profiles))
        #expect(viewModel.visibleProfiles == profiles)
        #expect(viewModel.hasFinishedProfiles == false)
    }

    @Test func loadFailureMovesToFailedWithMappedMessage() async {
        let viewModel = DiscoverViewModel(
            repository: MockDiscoverProfileRepository(outcome: .failure(.networkUnavailable), delay: .zero)
        )

        await viewModel.load()

        #expect(
            viewModel.state
                == .failed("The network is unavailable. Check your connection and try again.")
        )
    }

    @Test func loadEmptyListMovesToLoadedEmpty() async {
        let viewModel = DiscoverViewModel(
            repository: MockDiscoverProfileRepository(outcome: .empty, delay: .zero)
        )

        await viewModel.load()

        #expect(viewModel.state == .loaded([]))
        #expect(viewModel.visibleProfiles.isEmpty)
        #expect(viewModel.hasFinishedProfiles)
    }

    @Test func passShowsNextProfile() async {
        let profiles = MockDiscoverProfileRepository.sampleProfiles
        let viewModel = await loadedViewModel(profiles)

        viewModel.didPass()

        #expect(viewModel.lastAction == .pass)
        #expect(viewModel.currentIndex == 1)
        #expect(viewModel.visibleProfiles.first == profiles[1])
    }

    @Test func likeShowsNextProfile() async {
        let profiles = MockDiscoverProfileRepository.sampleProfiles
        let viewModel = await loadedViewModel(profiles)

        viewModel.didLike()

        #expect(viewModel.lastAction == .like)
        #expect(viewModel.currentIndex == 1)
        #expect(viewModel.visibleProfiles.first == profiles[1])
    }

    @Test func superLikeShowsNextProfile() async {
        let profiles = MockDiscoverProfileRepository.sampleProfiles
        let viewModel = await loadedViewModel(profiles)

        viewModel.didSuperLike()

        #expect(viewModel.lastAction == .superLike)
        #expect(viewModel.currentIndex == 1)
        #expect(viewModel.visibleProfiles.first == profiles[1])
    }

    @Test func actingOnLastProfileShowsEmptyState() async {
        let profiles = MockDiscoverProfileRepository.sampleProfiles
        let viewModel = await loadedViewModel(profiles)

        for _ in profiles {
            viewModel.didLike()
        }

        #expect(viewModel.currentIndex == profiles.count)
        #expect(viewModel.visibleProfiles.isEmpty)
        #expect(viewModel.hasFinishedProfiles)

        viewModel.didPass()
        #expect(viewModel.currentIndex == profiles.count)
        #expect(viewModel.lastAction == .like)
    }

    @Test func actionsBeforeLoadDoNotChangeIndex() {
        let viewModel = DiscoverViewModel(repository: MockDiscoverProfileRepository(delay: .zero))

        viewModel.didPass()
        viewModel.didLike()
        viewModel.didSuperLike()

        #expect(viewModel.currentIndex == 0)
        #expect(viewModel.lastAction == nil)
    }

    @Test func refreshReloadsProfilesFromTheStart() async {
        let repository = MockDiscoverProfileRepository(
            outcome: .success(MockDiscoverProfileRepository.sampleProfiles),
            delay: .zero
        )
        let viewModel = DiscoverViewModel(repository: repository)

        await viewModel.load()
        viewModel.didPass()
        await viewModel.refresh()

        #expect(repository.fetchCount == 2)
        #expect(viewModel.currentIndex == 0)
        #expect(viewModel.lastAction == nil)
        #expect(viewModel.visibleProfiles == MockDiscoverProfileRepository.sampleProfiles)
    }

    private func loadedViewModel(_ profiles: [DiscoverProfile]) async -> DiscoverViewModel {
        let viewModel = DiscoverViewModel(
            repository: MockDiscoverProfileRepository(outcome: .success(profiles), delay: .zero)
        )
        await viewModel.load()
        return viewModel
    }
}
