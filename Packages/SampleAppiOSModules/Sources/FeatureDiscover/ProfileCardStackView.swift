import Core
import DesignSystem
import SwiftUI

/// Front profile card with the next cards peeking behind it.
struct ProfileCardStackView: View {
    let profiles: [DiscoverProfile]
    @Binding var requestedExit: ProfileSwipeDirection?
    let onPass: () -> Void
    let onLike: () -> Void
    let onSuperLike: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            ForEach(Array(profiles.prefix(3).enumerated()).reversed(), id: \.element.id) { index, profile in
                card(profile, depth: index)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("discover.stack")
    }

    @ViewBuilder
    private func card(_ profile: DiscoverProfile, depth: Int) -> some View {
        let card = ProfileCardView(profile: profile)
            .padding(.bottom, DSSpacing.large)
            .scaleEffect(1 - CGFloat(depth) * 0.05, anchor: .center)
            .offset(y: CGFloat(depth) * DSSpacing.medium)
            .opacity(depth == 0 ? 1 : 0.95)
            .zIndex(Double(3 - depth))

        if depth == 0 {
            card
                .profileCardGesture(
                    profileID: profile.id,
                    requestedExit: $requestedExit,
                    onSwipeLeft: onPass,
                    onSwipeRight: onLike,
                    onSuperLike: onSuperLike
                )
        } else {
            card
                .accessibilityHidden(true)
                .allowsHitTesting(false)
        }
    }
}

#Preview("Profile Card Stack") {
    @Previewable @State var requestedExit: ProfileSwipeDirection?
    ProfileCardStackView(
        profiles: MockDiscoverProfileRepository.sampleProfiles,
        requestedExit: $requestedExit,
        onPass: {},
        onLike: {},
        onSuperLike: {}
    )
    .frame(height: 480)
    .padding(DSSpacing.large)
    .background(DSColor.discoverBackground)
}
