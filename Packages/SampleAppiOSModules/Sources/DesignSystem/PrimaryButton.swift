import SwiftUI

/// Full-width primary action button with a 44pt minimum hit target.
public struct PrimaryButton: View {
    private let title: LocalizedStringKey
    private let action: () -> Void

    public init(_ title: LocalizedStringKey, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(DSTypography.headline)
                .foregroundStyle(DSColor.surface)
                .frame(maxWidth: .infinity, minHeight: DSSpacing.minHitTarget)
        }
        .buttonStyle(.plain)
        .background(DSColor.accent)
        .clipShape(RoundedRectangle(cornerRadius: DSRadius.medium, style: .continuous))
        .accessibilityAddTraits(.isButton)
    }
}

#Preview("PrimaryButton Light") {
    PrimaryButton("Continue") {}
        .padding(DSSpacing.medium)
        .background(DSColor.background)
}

#Preview("PrimaryButton Dark") {
    PrimaryButton("Continue") {}
        .padding(DSSpacing.medium)
        .background(DSColor.background)
        .preferredColorScheme(.dark)
}

#Preview("PrimaryButton Large Dynamic Type") {
    PrimaryButton("Continue") {}
        .padding(DSSpacing.medium)
        .background(DSColor.background)
        .environment(\.dynamicTypeSize, .accessibility3)
}
