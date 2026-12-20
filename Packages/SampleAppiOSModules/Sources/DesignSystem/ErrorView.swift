import SwiftUI

/// Error state with a message and retry action.
public struct ErrorView: View {
    private let message: String
    private let retry: () -> Void

    public init(message: String, retry: @escaping () -> Void) {
        self.message = message
        self.retry = retry
    }

    public var body: some View {
        VStack(spacing: DSSpacing.medium) {
            Text(message)
                .font(DSTypography.body)
                .foregroundStyle(DSColor.textPrimary)
                .multilineTextAlignment(.center)
            PrimaryButton("Retry", action: retry)
        }
        .padding(DSSpacing.large)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
    }
}

#Preview("ErrorView Light") {
    ErrorView(message: "Could not load items.") {}
        .background(DSColor.background)
}

#Preview("ErrorView Dark") {
    ErrorView(message: "Could not load items.") {}
        .background(DSColor.background)
        .preferredColorScheme(.dark)
}

#Preview("ErrorView Large Dynamic Type") {
    ErrorView(message: "Could not load items.") {}
        .background(DSColor.background)
        .environment(\.dynamicTypeSize, .accessibility3)
}
