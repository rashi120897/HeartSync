import Core
import DesignSystem
import SwiftUI

/// Card showing a car's rate, photo, and rental specs.
struct CarCardView: View {
    let car: Car

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.small) {
            header
            Divider()
            HStack(alignment: .center, spacing: DSSpacing.medium) {
                carImage
                specs
            }
        }
        .padding(DSSpacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DSColor.surface)
        .accessibilityElement(children: .contain)
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(car.name)
                .font(DSTypography.headline)
                .foregroundStyle(DSColor.accent)
            Spacer(minLength: DSSpacing.small)
            Text("€\(car.dailyRateEuros)/day")
                .font(DSTypography.body)
                .foregroundStyle(DSColor.accent)
        }
        .accessibilityElement(children: .combine)
    }

    private var carImage: some View {
        Image(car.imageName, bundle: .main)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: 160, minHeight: 72)
            .accessibilityLabel(car.name)
    }

    private var specs: some View {
        VStack(alignment: .leading, spacing: DSSpacing.small) {
            specRow(systemImage: "car.fill", text: car.category)
            specRow(systemImage: "gearshape", text: transmissionLabel)
            specRow(systemImage: "snowflake", text: car.hasAirConditioning ? "Yes" : "No")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var transmissionLabel: String {
        switch car.transmission {
        case .automatic:
            "Automatic Transmission"
        case .manual:
            "Manual Transmission"
        }
    }

    private func specRow(systemImage: String, text: String) -> some View {
        HStack(spacing: DSSpacing.small) {
            Image(systemName: systemImage)
                .foregroundStyle(DSColor.accent)
                .frame(width: DSSpacing.large)
                .accessibilityHidden(true)
            Text(text)
                .font(DSTypography.body)
                .foregroundStyle(DSColor.textPrimary)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview("CarCardView") {
    CarCardView(car: MockCarRepository.sampleCars[0])
        .padding(DSSpacing.medium)
        .background(DSColor.background)
}
