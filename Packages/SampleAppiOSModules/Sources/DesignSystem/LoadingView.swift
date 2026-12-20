import SwiftUI

/// Centered loading indicator with an accessibility label.
public struct LoadingView: View {
    public init() {}

    public var body: some View {
        ProgressView()
            .controlSize(.large)
            .tint(DSColor.accent)
            .frame(maxWidth: .infinity, minHeight: DSSpacing.minHitTarget)
            .accessibilityLabel(Text("Loading"))
    }
}

#Preview("LoadingView Light") {
    LoadingView()
        .padding(DSSpacing.medium)
        .background(DSColor.background)
}

#Preview("LoadingView Dark") {
    LoadingView()
        .padding(DSSpacing.medium)
        .background(DSColor.background)
        .preferredColorScheme(.dark)
}

#Preview("LoadingView Large Dynamic Type") {
    LoadingView()
        .padding(DSSpacing.medium)
        .background(DSColor.background)
        .environment(\.dynamicTypeSize, .accessibility3)
}
