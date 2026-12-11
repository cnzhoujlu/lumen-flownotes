import SwiftUI

struct ActivityRow: View {
    let activity: RecentActivity

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(activity.kind.tint.opacity(0.12))

                Image(systemName: activity.kind.symbol)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(activity.kind.tint)
            }
            .frame(width: 34, height: 34)

            VStack(alignment: .leading, spacing: 3) {
                Text(activity.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(activity.courseName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Text(activity.relativeTime)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .lineLimit(1)
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
    }
}

struct ClassFlowCard: View {
    let snapshot: ClassFlowSnapshot

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: [
                    snapshot.color,
                    snapshot.color.opacity(0.78),
                    snapshot.color.opacity(0.52)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
                .frame(width: 230, height: 230)
                .offset(x: 150, y: -92)

            Circle()
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
                .frame(width: 150, height: 150)
                .offset(x: 190, y: -52)

            Image(systemName: snapshot.symbol)
                .font(.system(size: 112, weight: .ultraLight))
                .foregroundStyle(Color.white.opacity(0.09))
                .offset(x: 126, y: 20)

            LinearGradient(
                colors: [.clear, Color.black.opacity(0.24)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Text(snapshot.courseName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.92))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(.white.opacity(0.14), in: Capsule())

                    Spacer(minLength: 8)

                    Image(systemName: "play.rectangle.fill")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(.white.opacity(0.92))
                }

                Spacer(minLength: 12)

                Text(snapshot.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                        Text(snapshot.dateText)
                    }

                    Text("·")

                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                        Text(snapshot.durationText)
                    }
                }
                .font(.caption)
                .foregroundStyle(.white.opacity(0.80))
            }
            .padding(LumenTheme.cardPadding)
        }
        .frame(maxWidth: .infinity, minHeight: 176, alignment: .bottomLeading)
        .clipShape(RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
        }
        .shadow(
            color: LumenTheme.shadowColor,
            radius: LumenTheme.shadowRadius,
            y: LumenTheme.shadowY
        )
        .contentShape(RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(snapshot.courseName)，\(snapshot.title)，\(snapshot.durationText)")
        .accessibilityAddTraits(.isButton)
    }
}
