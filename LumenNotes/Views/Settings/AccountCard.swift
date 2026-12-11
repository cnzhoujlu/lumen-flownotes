import SwiftUI

struct AccountCard: View {
    @Environment(AuthStore.self) private var auth

    private var profile: UserProfile {
        auth.isSignedIn
            ? auth.displayProfile
            : UserProfile(name: "Lumen", email: "", plan: "未登录")
    }

    var body: some View {
        HStack(spacing: 12) {
            ProfileAvatar(profile: profile, size: 48)

            VStack(alignment: .leading, spacing: 3) {
                Text(auth.isSignedIn ? profile.name : "登录 Lumen")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)

                Text(auth.isSignedIn ? profile.emailDisplay : "同步主 App 课程与账户")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Text(auth.isSignedIn ? profile.plan : "未登录")
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(Color.primary.opacity(0.05), in: Capsule())
        }
        .padding(.vertical, 3)
        .accessibilityElement(children: .combine)
    }
}
