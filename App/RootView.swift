import Core
import DesignSystem
import FeatureBrowse
import FeatureDiscover
import FeatureHome
import SwiftUI

/// App shell with the Discover, chat, and profile tabs from the Discover design.
struct RootView: View {
    let container: AppContainer
    @State private var selectedTab: AppTab = .discover

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch selectedTab {
                case .discover:
                    container.makeDiscoverView()
                case .chat:
                    EmptyStateView(
                        title: "Chat",
                        message: "Your conversations will show up here."
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(DSColor.discoverBackground)
                    .accessibilityIdentifier("chat.placeholder")
                case .profile:
                    EmptyStateView(
                        title: "Profile",
                        message: "Your profile details will show up here."
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(DSColor.discoverBackground)
                    .accessibilityIdentifier("profile.placeholder")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            DiscoverTabBar(selectedTab: $selectedTab)
        }
        .background(DSColor.discoverBackground.ignoresSafeArea())
    }
}

private enum AppTab: Hashable {
    case discover
    case chat
    case profile
}

/// Icon-only bottom bar with flame, chat, and profile icons.
private struct DiscoverTabBar: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        HStack {
            tabButton(.discover, systemImage: "flame.fill", label: "Discover", identifier: "tab.discover")
            tabButton(.chat, systemImage: "bubble.left.fill", label: "Chat", identifier: "tab.chat")
            tabButton(.profile, systemImage: "person.crop.circle.fill", label: "Profile", identifier: "tab.profile")
        }
        .padding(.top, DSSpacing.small)
        .padding(.horizontal, DSSpacing.extraLarge)
        .background(DSColor.discoverBackground)
    }

    private func tabButton(
        _ tab: AppTab,
        systemImage: String,
        label: LocalizedStringKey,
        identifier: String
    ) -> some View {
        Button {
            selectedTab = tab
        } label: {
            Image(systemName: systemImage)
                .font(DSTypography.title3)
                .foregroundStyle(selectedTab == tab ? DSColor.discoverPass : DSColor.discoverTabInactive)
                .frame(maxWidth: .infinity, minHeight: DSSpacing.minHitTarget)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
        .accessibilityIdentifier(identifier)
        .accessibilityAddTraits(selectedTab == tab ? .isSelected : [])
    }
}

#Preview("Root Discover") {
    RootView(
        container: AppContainer(
            environment: AppEnvironment(
                apiBaseURL: URL(fileURLWithPath: "/"),
                environmentName: "Debug"
            ),
            itemRepository: MockItemRepository(),
            carRepository: MockCarRepository(delay: .zero),
            discoverProfileRepository: MockDiscoverProfileRepository(delay: .zero),
            appVersion: "1.0"
        )
    )
}
