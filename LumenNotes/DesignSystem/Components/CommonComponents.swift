import SwiftUI

struct SectionHeader: View {
    let title: String
    let subtitle: String?

    init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)

            if let subtitle {
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityAddTraits(.isHeader)
    }
}

struct StatusPill: View {
    let text: String
    var tint: Color = .accentColor

    var body: some View {
        Text(text)
            .font(.caption2.weight(.medium))
            .foregroundStyle(tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(tint.opacity(0.12), in: Capsule())
    }
}

struct CourseCover: View {
    let symbol: String
    let color: Color
    var cornerRadius: CGFloat = LumenTheme.smallRadius
    var symbolSize: CGFloat = 34

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            color.opacity(0.92),
                            color.opacity(0.66),
                            color.opacity(0.42)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Circle()
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
                .frame(width: symbolSize * 2.8, height: symbolSize * 2.8)
                .offset(x: symbolSize * 1.5, y: -symbolSize * 1.7)

            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: symbolSize * 1.3, height: symbolSize * 1.3)
                .offset(x: -symbolSize * 2.1, y: symbolSize * 1.8)

            Image(systemName: symbol)
                .font(.system(size: symbolSize, weight: .medium))
                .foregroundStyle(.white.opacity(0.94))
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
        }
        .accessibilityHidden(true)
    }
}

struct ProfileAvatar: View {
    let profile: UserProfile
    var size: CGFloat = 52

    private var avatarStyle: (colors: [Color], symbol: String?) {
        switch profile.avatarKey ?? "" {
        case "avatar-1": return ([Color(hex: "#F59E0B"), Color(hex: "#EF4444")], "sun.max.fill")
        case "avatar-2": return ([Color(hex: "#06B6D4"), Color(hex: "#3B82F6")], "drop.fill")
        case "avatar-3": return ([Color(hex: "#10B981"), Color(hex: "#14B8A6")], "leaf.fill")
        case "avatar-4": return ([Color(hex: "#6366F1"), Color(hex: "#8B5CF6")], "moon.stars.fill")
        case "avatar-5": return ([Color(hex: "#F97316"), Color(hex: "#EC4899")], "flame.fill")
        case "avatar-6": return ([Color(hex: "#64748B"), Color(hex: "#334155")], "person.fill")
        default: return ([Color(hex: "#3E5C76"), Color(hex: "#7C92A6")], nil)
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: avatarStyle.colors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            if let symbol = avatarStyle.symbol {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.36, weight: .semibold))
                    .foregroundStyle(.white)
            } else {
                Text(profile.initials)
                    .font(.system(size: size * 0.32, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: size, height: size)
        .overlay {
            Circle()
                .strokeBorder(Color.white.opacity(0.20), lineWidth: 1)
        }
        .accessibilityHidden(true)
    }
}
