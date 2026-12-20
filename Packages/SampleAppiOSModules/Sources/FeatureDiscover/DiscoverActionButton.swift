import DesignSystem
import SwiftUI

/// One circular icon button used by the Discover action bar.
struct DiscoverActionButton: View {
    let systemImage: String
    let tint: Color
    let diameter: CGFloat
    let iconFont: Font
    let accessibilityLabel: LocalizedStringKey
    let accessibilityIdentifier: String
    var action: (() -> Void)?

    var body: some View {
        Button {
            action?()
        } label: {
            Image(systemName: systemImage)
                .font(iconFont)
                .foregroundStyle(tint)
                .frame(width: diameter, height: diameter)
                .background(DSColor.discoverButton, in: Circle())
                .shadow(color: DSColor.discoverShadow, radius: 10, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(accessibilityLabel))
        .accessibilityIdentifier(accessibilityIdentifier)
    }
}

#Preview("Discover Action Button") {
    DiscoverActionButton(
        systemImage: "heart.fill",
        tint: DSColor.discoverLike,
        diameter: 64,
        iconFont: .title2,
        accessibilityLabel: "Like",
        accessibilityIdentifier: "discover.like",
        action: {}
    )
    .padding(DSSpacing.large)
    .background(DSColor.discoverBackground)
}
