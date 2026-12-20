import Core
import DesignSystem
import SwiftUI

/// Home screen. Owns its ViewModel and renders DesignSystem states.
public struct HomeView<BrowseDestination: View>: View {
    @State private var viewModel: HomeViewModel
    private let browseDestination: BrowseDestination

    public init(
        repository: any ItemRepository,
        @ViewBuilder browseDestination: () -> BrowseDestination
    ) {
        _viewModel = State(initialValue: HomeViewModel(repository: repository))
        self.browseDestination = browseDestination()
    }

    public var body: some View {
        @Bindable var viewModel = viewModel
        NavigationStack(path: $viewModel.path) {
            HomeContentView(
                state: viewModel.state,
                onRetry: { await viewModel.refresh() },
                onSelect: viewModel.didSelect
            )
            .navigationTitle("Home")
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .detail(let item):
                    ItemDetailView(item: item)
                case .browse:
                    browseDestination
                }
            }
            .task {
                await viewModel.load()
            }
            .refreshable {
                await viewModel.refresh()
            }
        }
    }
}

/// Switches over `ViewState` using DesignSystem components.
private struct HomeContentView: View {
    let state: ViewState<[Item]>
    let onRetry: () async -> Void
    let onSelect: (Item) -> Void

    var body: some View {
        Group {
            switch state {
            case .idle, .loading:
                LoadingView()
            case .loaded(let items) where items.isEmpty:
                emptyList
            case .loaded(let items):
                itemList(items)
            case .failed(let message):
                failedList(message)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DSColor.background)
    }

    private var browseLink: some View {
        NavigationLink(value: HomeRoute.browse) {
            Text("Browse cars")
                .font(DSTypography.body)
                .foregroundStyle(DSColor.accent)
                .frame(maxWidth: .infinity, minHeight: DSSpacing.minHitTarget, alignment: .leading)
        }
        .listRowBackground(DSColor.surface)
        .accessibilityIdentifier("home.browse")
    }

    private var emptyList: some View {
        List {
            browseLink
            EmptyStateView(title: "No items", message: "Items you add will show up here.")
                .listRowBackground(DSColor.background)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .accessibilityIdentifier("home.list")
    }

    private func failedList(_ message: String) -> some View {
        List {
            browseLink
            ErrorView(message: message) {
                Task {
                    await onRetry()
                }
            }
            .listRowBackground(DSColor.background)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private func itemList(_ items: [Item]) -> some View {
        List {
            browseLink
            ForEach(items) { item in
                Button {
                    onSelect(item)
                } label: {
                    ItemRow(item: item)
                }
                .buttonStyle(.plain)
                .listRowBackground(DSColor.surface)
                .accessibilityIdentifier("home.item.\(item.id.uuidString)")
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .accessibilityIdentifier("home.list")
    }
}

#Preview("Home Loaded") {
    HomeView(repository: MockItemRepository(outcome: .success(MockItemRepository.sampleItems))) {
        Text("Browse")
    }
}

#Preview("Home Loading") {
    HomeView(repository: HangingItemRepository()) {
        Text("Browse")
    }
}

#Preview("Home Empty") {
    HomeView(repository: MockItemRepository(outcome: .empty)) {
        Text("Browse")
    }
}

#Preview("Home Error") {
    HomeView(repository: MockItemRepository(outcome: .failure(.networkUnavailable))) {
        Text("Browse")
    }
}
