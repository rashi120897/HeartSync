import SwiftUI

/// Empty state with a title and supporting message.
public struct EmptyStateView: View {
    private let title: LocalizedStringKey
    private let message: LocalizedStringKey

    public init(title: LocalizedStringKey, message: LocalizedStringKey) {
        self.title = title
        self.message = message
    }

    public var body: some View {
        VStack(spacing: DSSpacing.small) {
            Text(title)
                .font(DSTypography.title)
                .foregroundStyle(DSColor.textPrimary)
            Text(message)
                .font(DSTypography.body)
                .foregroundStyle(DSColor.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(DSSpacing.large)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

#Preview("EmptyStateView Light") {
    EmptyStateView(title: "No items", message: "Items you add will show up here.")
        .background(DSColor.background)
}

#Preview("EmptyStateView Dark") {
    EmptyStateView(title: "No items", message: "Items you add will show up here.")
        .background(DSColor.background)
        .preferredColorScheme(.dark)
}

#Preview("EmptyStateView Large Dynamic Type") {
    EmptyStateView(title: "No items", message: "Items you add will show up here.")
        .background(DSColor.background)
        .environment(\.dynamicTypeSize, .accessibility3)
}
