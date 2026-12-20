import Core
import DesignSystem
import SwiftUI

/// Simple detail screen for a selected item.
struct ItemDetailView: View {
    let item: Item

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.medium) {
            Text(item.title)
                .font(DSTypography.title)
                .foregroundStyle(DSColor.textPrimary)
            Text(item.id.uuidString)
                .font(DSTypography.caption)
                .foregroundStyle(DSColor.textSecondary)
            Spacer()
        }
        .padding(DSSpacing.large)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(DSColor.background)
        .navigationTitle(item.title)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.detail")
    }
}

#Preview("ItemDetailView") {
    NavigationStack {
        ItemDetailView(item: MockItemRepository.sampleItems[0])
    }
}
