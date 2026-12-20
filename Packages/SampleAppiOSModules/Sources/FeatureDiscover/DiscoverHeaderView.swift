import DesignSystem
import SwiftUI

/// Pink Discover header with the title and the two-icon mode switch.
struct DiscoverHeaderView: View {
    var body: some View {
        HStack(alignment: .center) {
            Text("Discover")
                .font(DSTypography.largeTitle.weight(.bold))
                .foregroundStyle(DSColor.discoverHeaderText)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: DSSpacing.small)
            modeSwitch
        }
        .padding(.horizontal, DSSpacing.large)
        .padding(.top, DSSpacing.small)
        .padding(.bottom, DSSpacing.extraLarge + DSSpacing.extraLarge)
        .frame(maxWidth: .infinity)
        .background(alignment: .top) {
            DiscoverHeaderShape()
                .fill(DSColor.discoverHeader)
                .ignoresSafeArea(edges: .top)
        }
    }

    private var modeSwitch: some View {
        HStack(spacing: 0) {
            Image(systemName: "person.fill")
                .font(DSTypography.callout.weight(.semibold))
                .foregroundStyle(DSColor.discoverHeader)
                .frame(width: DSSpacing.minHitTarget, height: 32)
                .background(DSColor.discoverHeaderText, in: Capsule())
                .accessibilityLabel(Text("Individual profiles"))

            Image(systemName: "person.2.fill")
                .font(DSTypography.callout.weight(.semibold))
                .foregroundStyle(DSColor.discoverHeaderText.opacity(0.85))
                .frame(width: DSSpacing.minHitTarget, height: 32)
                .accessibilityLabel(Text("Group profiles"))
        }
        .padding(DSSpacing.extraSmall / 2)
        .background(DSColor.discoverHeaderText.opacity(0.28), in: Capsule())
        .accessibilityElement(children: .contain)
    }
}

/// Header background whose lower edge curves downward at the center.
struct DiscoverHeaderShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let curveDepth: CGFloat = 28
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - curveDepth))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY - curveDepth),
            control: CGPoint(x: rect.midX, y: rect.maxY + curveDepth)
        )
        path.closeSubpath()
        return path
    }
}

#Preview("Discover Header") {
    VStack {
        DiscoverHeaderView()
        Spacer()
    }
    .background(DSColor.discoverBackground)
}

#Preview("Discover Header Dark") {
    VStack {
        DiscoverHeaderView()
        Spacer()
    }
    .background(DSColor.discoverBackground)
    .preferredColorScheme(.dark)
}
