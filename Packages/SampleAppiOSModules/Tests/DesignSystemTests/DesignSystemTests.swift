import Testing

@testable import DesignSystem

struct DesignSystemTests {
    @Test func spacingTokensMatchExpectedScale() {
        #expect(DSSpacing.extraSmall == 4)
        #expect(DSSpacing.small == 8)
        #expect(DSSpacing.medium == 16)
        #expect(DSSpacing.large == 24)
        #expect(DSSpacing.extraLarge == 32)
        #expect(DSSpacing.minHitTarget == 44)
    }

    @Test func radiusTokensMatchExpectedScale() {
        #expect(DSRadius.small == 8)
        #expect(DSRadius.medium == 12)
        #expect(DSRadius.large == 16)
    }
}
