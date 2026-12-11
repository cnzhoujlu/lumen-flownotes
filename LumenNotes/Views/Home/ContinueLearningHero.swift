import SwiftUI
import UIKit

struct ContinueLearningHero: View {
    let item: ContinueLearning

    @EnvironmentObject private var writingRouter: WritingRouter
    @Environment(\.materialStyle) private var materialStyle
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        ZStack {
            background

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .bottom, spacing: 24) {
                    textBlock
                    Spacer(minLength: 24)
                    action
                }

                VStack(alignment: .leading, spacing: 20) {
                    textBlock
                    action
                }
            }
            .padding(24)
        }
        .frame(minHeight: 190)
        .clipShape(RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
        }
        .shadow(
            color: LumenTheme.shadowColor,
            radius: LumenTheme.shadowRadius,
            y: LumenTheme.shadowY
        )
        .accessibilityElement(children: .contain)
    }

    private var background: some View {
        ZStack {
            RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous)
                .fill(surfaceStyle)

            RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            item.course.color.opacity(0.34),
                            item.course.color.opacity(0.10),
                            Color.clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Circle()
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
                .frame(width: 270, height: 270)
                .offset(x: 250, y: -76)

            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                .frame(width: 380, height: 380)
                .offset(x: 300, y: -46)

            Image(systemName: item.course.symbol)
                .font(.system(size: 144, weight: .ultraLight))
                .foregroundStyle(Color.white.opacity(0.07))
                .offset(x: 226, y: 26)
        }
    }

    private var surfaceStyle: AnyShapeStyle {
        if materialStyle == .matte || reduceTransparency {
            return AnyShapeStyle(Color(uiColor: .secondarySystemGroupedBackground))
        }
        return AnyShapeStyle(.ultraThinMaterial)
    }

    private var textBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 7) {
                Circle()
                    .fill(item.course.color)
                    .frame(width: 6, height: 6)

                Text("继续学习")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Text(item.subtitle)
                .font(.title.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            HStack(spacing: 6) {
                Image(systemName: "clock")
                Text(item.lastStudiedText)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .frame(minWidth: 260, maxWidth: 640, alignment: .leading)
    }

    private var action: some View {
        Button {
            writingRouter.openContinueLearning(item)
        } label: {
            Label("恢复现场", systemImage: "play.circle.fill")
                .font(.headline)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
    }
}
