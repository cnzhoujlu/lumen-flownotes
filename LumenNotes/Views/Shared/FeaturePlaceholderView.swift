import SwiftUI
import UIKit

struct FeaturePlaceholderView: View {
    let title: String
    let systemImage: String
    let detail: String

    @Environment(\.lumenAccent) private var accent
    @Environment(\.materialStyle) private var materialStyle
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    init(
        title: String,
        systemImage: String,
        detail: String = "这个功能将在后续阶段接入。"
    ) {
        self.title = title
        self.systemImage = systemImage
        self.detail = detail
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .fill(surfaceStyle)

                    Circle()
                        .strokeBorder(accent.opacity(0.20), lineWidth: 1)

                    Image(systemName: systemImage)
                        .font(.system(size: 38, weight: .light))
                        .foregroundStyle(accent)
                }
                .frame(width: 108, height: 108)
                .shadow(
                    color: LumenTheme.shadowColor,
                    radius: LumenTheme.shadowRadius,
                    y: LumenTheme.shadowY
                )

                VStack(spacing: 10) {
                    Text("功能开发中")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.primary)

                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: 440)
                }

                StatusPill(text: "即将开放", tint: accent)
            }
            .frame(maxWidth: .infinity, minHeight: 540)
            .padding(.horizontal, LumenTheme.pagePadding)
            .padding(.vertical, 32)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .lumenPageBackground()
    }

    private var surfaceStyle: AnyShapeStyle {
        if materialStyle == .matte || reduceTransparency {
            return AnyShapeStyle(Color(uiColor: .secondarySystemGroupedBackground))
        }
        return AnyShapeStyle(.ultraThinMaterial)
    }
}
