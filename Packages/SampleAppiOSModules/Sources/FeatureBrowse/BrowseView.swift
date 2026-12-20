import Core
import DesignSystem
import SwiftUI

/// Browse screen. Owns its ViewModel and renders the mock car list.
public struct BrowseView: View {
    @State private var viewModel: BrowseViewModel

    public init(repository: any CarRepository) {
        _viewModel = State(initialValue: BrowseViewModel(repository: repository))
    }

    public var body: some View {
        BrowseContentView(
            state: viewModel.state,
            onRetry: { await viewModel.refresh() }
        )
        .navigationTitle("Browse test2")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(DSColor.accent, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .task {
            await viewModel.load()
        }
        .refreshable {
            await viewModel.refresh()
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("browse.screen")
    }
}

/// Switches over `ViewState` using DesignSystem components.
private struct BrowseContentView: View {
    let state: ViewState<[Car]>
    let onRetry: () async -> Void

    var body: some View {
        Group {
            switch state {
            case .idle, .loading:
                LoadingView()
            case .loaded(let cars) where cars.isEmpty:
                EmptyStateView(title: "No cars", message: "Cars you can rent will show up here.")
            case .loaded(let cars):
                carList(cars)
            case .failed(let message):
                ErrorView(message: message) {
                    Task {
                        await onRetry()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DSColor.background)
    }

    private func carList(_ cars: [Car]) -> some View {
        ScrollView {
            LazyVStack(spacing: DSSpacing.small) {
                ForEach(cars) { car in
                    CarCardView(car: car)
                        .accessibilityIdentifier("browse.car.\(car.id.uuidString)")
                }
            }
        }
        .accessibilityIdentifier("browse.list")
    }
}

#Preview("Browse Loaded") {
    NavigationStack {
        BrowseView(
            repository: MockCarRepository(
                outcome: .success(MockCarRepository.sampleCars),
                delay: .zero
            )
        )
    }
}

#Preview("Browse Loading") {
    NavigationStack {
        BrowseView(repository: HangingCarRepository())
    }
}

#Preview("Browse Empty") {
    NavigationStack {
        BrowseView(repository: MockCarRepository(outcome: .empty, delay: .zero))
    }
}

#Preview("Browse Error") {
    NavigationStack {
        BrowseView(repository: MockCarRepository(outcome: .failure(.networkUnavailable), delay: .zero))
    }
}

#Preview("Browse Dark") {
    NavigationStack {
        BrowseView(
            repository: MockCarRepository(
                outcome: .success(MockCarRepository.sampleCars),
                delay: .zero
            )
        )
    }
    .preferredColorScheme(.dark)
}
