import DesignSystem
import SwiftUI

/// Rewind, pass, super like, like, and boost buttons below the profile card.
struct DiscoverActionBar: View {
    let isEnabled: Bool
    let onPass: () -> Void
    let onSuperLike: () -> Void
    let onLike: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: DSSpacing.medium) {
            DiscoverActionButton(
                systemImage: "arrow.counterclockwise",
                tint: DSColor.discoverRewind,
                diameter: 48,
                iconFont: .title3.weight(.bold),
                accessibilityLabel: "Rewind",
                accessibilityIdentifier: "discover.rewind"
            )
            DiscoverActionButton(
                systemImage: "xmark",
                tint: DSColor.discoverPass,
                diameter: 64,
                iconFont: .title.weight(.semibold),
                accessibilityLabel: "Pass",
                accessibilityIdentifier: "discover.pass",
                action: isEnabled ? onPass : nil
            )
            DiscoverActionButton(
                systemImage: "star.fill",
                tint: DSColor.discoverSuperLike,
                diameter: 48,
                iconFont: .title3,
                accessibilityLabel: "Super like",
                accessibilityIdentifier: "discover.superLike",
                action: isEnabled ? onSuperLike : nil
            )
            DiscoverActionButton(
                systemImage: "heart.fill",
                tint: DSColor.discoverLike,
                diameter: 64,
                iconFont: .title2,
                accessibilityLabel: "Like",
                accessibilityIdentifier: "discover.like",
                action: isEnabled ? onLike : nil
            )
            DiscoverActionButton(
                systemImage: "bolt.fill",
                tint: DSColor.discoverBoost,
                diameter: 48,
                iconFont: .title3,
                accessibilityLabel: "Boost",
                accessibilityIdentifier: "discover.boost"
            )
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview("Discover Action Bar") {
    DiscoverActionBar(isEnabled: true, onPass: {}, onSuperLike: {}, onLike: {})
        .padding(DSSpacing.large)
        .background(DSColor.discoverBackground)
}
