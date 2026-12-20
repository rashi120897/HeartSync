import Core
import DesignSystem
import SwiftUI

/// Single row in the Home list.
struct ItemRow: View {
    let item: Item

    var body: some View {
        Text(item.title)
            .font(DSTypography.body)
            .foregroundStyle(DSColor.textPrimary)
            .frame(maxWidth: .infinity, minHeight: DSSpacing.minHitTarget, alignment: .leading)
            .accessibilityLabel(item.title)
    }
}

#Preview("ItemRow") {
    ItemRow(item: MockItemRepository.sampleItems[0])
        .padding(DSSpacing.medium)
        .background(DSColor.background)
}
