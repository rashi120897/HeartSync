import Core
import DesignSystem
import SwiftUI

/// Profile card with the photo, name and age, job line, mutual friends, and info icon.
struct ProfileCardView: View {
    let profile: DiscoverProfile

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(minHeight: 280, maxHeight: .infinity)
                .overlay {
                    Image(profile.imageName, bundle: .main)
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
                .accessibilityElement()
                .accessibilityLabel(Text("Photo of \(profile.name)"))

            details
                .padding(.horizontal, DSSpacing.medium)
                .padding(.vertical, DSSpacing.medium)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(DSColor.discoverCard)
        }
        .background(DSColor.discoverCard)
        .clipShape(RoundedRectangle(cornerRadius: DSRadius.medium, style: .continuous))
        .shadow(color: DSColor.discoverShadow, radius: 16, x: 0, y: 8)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("discover.card.\(profile.id.uuidString)")
    }

    private var details: some View {
        HStack(alignment: .center, spacing: DSSpacing.small) {
            VStack(alignment: .leading, spacing: DSSpacing.extraSmall) {
                Text("\(profile.name), \(profile.age)")
                    .font(DSTypography.headline)
                    .foregroundStyle(DSColor.discoverName)
                Text(profile.headline)
                    .font(DSTypography.subheadline)
                    .foregroundStyle(DSColor.textSecondary)
                Text("\(profile.mutualFriendCount) mutual friends")
                    .font(DSTypography.subheadline)
                    .foregroundStyle(DSColor.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "info.circle")
                .font(DSTypography.title2)
                .foregroundStyle(DSColor.textSecondary.opacity(0.7))
                .frame(width: DSSpacing.minHitTarget, height: DSSpacing.minHitTarget)
                .accessibilityLabel(Text("Profile information"))
        }
    }
}

#Preview("Profile Card") {
    ProfileCardView(profile: MockDiscoverProfileRepository.sampleProfiles[0])
        .frame(height: 460)
        .padding(DSSpacing.large)
        .background(DSColor.discoverBackground)
}
