import SwiftUI
import UIKit

struct GlassCard<Content: View>: View {
    @Environment(\.materialStyle) private var materialStyle
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    let cornerRadius: CGFloat
    let content: Content

    init(
        cornerRadius: CGFloat = LumenTheme.cardRadius,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        content
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(fillStyle)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(strokeStyle, lineWidth: 1)
                    }
                    .shadow(
                        color: LumenTheme.shadowColor,
                        radius: LumenTheme.shadowRadius,
                        y: LumenTheme.shadowY
                    )
            }
    }

    private var fillStyle: AnyShapeStyle {
        if materialStyle == .matte || reduceTransparency {
            return AnyShapeStyle(Color(uiColor: .secondarySystemGroupedBackground))
        }
        return AnyShapeStyle(.regularMaterial)
    }

    private var strokeStyle: LinearGradient {
        if materialStyle == .matte {
            return LinearGradient(
                colors: [
                    Color(uiColor: .separator).opacity(0.35),
                    Color(uiColor: .separator).opacity(0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }

        return LinearGradient(
            colors: [
                Color.white.opacity(colorScheme == .dark ? 0.16 : 0.48),
                Color.white.opacity(colorScheme == .dark ? 0.03 : 0.10)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
