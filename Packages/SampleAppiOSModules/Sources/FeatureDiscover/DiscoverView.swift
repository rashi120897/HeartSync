import Core
import DesignSystem
import SwiftUI

/// Discover screen. Owns its ViewModel and renders the profile card stack.
public struct DiscoverView: View {
    @State private var viewModel: DiscoverViewModel
    @State private var requestedExit: ProfileSwipeDirection?

    public init(repository: any DiscoverProfileRepository) {
        _viewModel = State(initialValue: DiscoverViewModel(repository: repository))
    }

    public var body: some View {
        VStack(spacing: 0) {
            DiscoverHeaderView()
            DiscoverContentView(
                state: viewModel.state,
                profiles: viewModel.visibleProfiles,
                hasFinishedProfiles: viewModel.hasFinishedProfiles,
                requestedExit: $requestedExit,
                onRetry: { await viewModel.refresh() },
                onPass: viewModel.didPass,
                onLike: viewModel.didLike,
                onSuperLike: viewModel.didSuperLike
            )
        }
        .background(DSColor.discoverBackground.ignoresSafeArea())
        .task {
            await viewModel.load()
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("discover.screen")
    }
}

/// Switches over `ViewState` and lays out the card stack and action bar.
private struct DiscoverContentView: View {
    let state: ViewState<[DiscoverProfile]>
    let profiles: [DiscoverProfile]
    let hasFinishedProfiles: Bool
    @Binding var requestedExit: ProfileSwipeDirection?
    let onRetry: () async -> Void
    let onPass: () -> Void
    let onLike: () -> Void
    let onSuperLike: () -> Void

    var body: some View {
        VStack(spacing: DSSpacing.large) {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, DSSpacing.large)
                .padding(.top, -DSSpacing.extraLarge - DSSpacing.medium)

            DiscoverActionBar(
                isEnabled: !profiles.isEmpty && requestedExit == nil,
                onPass: { requestedExit = .left },
                onSuperLike: { requestedExit = .upward },
                onLike: { requestedExit = .right }
            )
            .padding(.horizontal, DSSpacing.medium)
            .padding(.bottom, DSSpacing.medium)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case .idle, .loading:
            LoadingView()
        case .failed(let message):
            ErrorView(message: message) {
                Task {
                    await onRetry()
                }
            }
        case .loaded where profiles.isEmpty || hasFinishedProfiles:
            EmptyStateView(
                title: "No more profiles",
                message: "You have seen everyone for now. Check back later."
            )
            .accessibilityIdentifier("discover.empty")
        case .loaded:
            ProfileCardStackView(
                profiles: profiles,
                requestedExit: $requestedExit,
                onPass: onPass,
                onLike: onLike,
                onSuperLike: onSuperLike
            )
        }
    }
}

#Preview("Discover Loaded") {
    DiscoverView(repository: MockDiscoverProfileRepository(delay: .zero))
}

#Preview("Discover Loading") {
    DiscoverView(repository: HangingDiscoverProfileRepository())
}

#Preview("Discover Empty") {
    DiscoverView(repository: MockDiscoverProfileRepository(outcome: .empty, delay: .zero))
}

#Preview("Discover Error") {
    DiscoverView(
        repository: MockDiscoverProfileRepository(outcome: .failure(.networkUnavailable), delay: .zero)
    )
}

#Preview("Discover Dark") {
    DiscoverView(repository: MockDiscoverProfileRepository(delay: .zero))
        .preferredColorScheme(.dark)
}
