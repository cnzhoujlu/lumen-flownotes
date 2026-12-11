import SwiftUI
import UIKit

private struct ToastBanner: View {
    let message: String

    @Environment(\.materialStyle) private var materialStyle
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.tint)

            Text(message)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background {
            Capsule()
                .fill(fillStyle)
                .overlay {
                    Capsule()
                        .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
                }
                .shadow(
                    color: Color.black.opacity(0.08),
                    radius: 12,
                    y: 5
                )
        }
        .accessibilityElement(children: .combine)
    }

    private var fillStyle: AnyShapeStyle {
        if materialStyle == .matte || reduceTransparency {
            return AnyShapeStyle(Color(uiColor: .secondarySystemGroupedBackground))
        }
        return AnyShapeStyle(.regularMaterial)
    }
}

private struct ToastOverlayModifier: ViewModifier {
    @Environment(ToastCenter.self) private var toast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let message = toast.message {
                    ToastBanner(message: message)
                        .padding(.horizontal, LumenTheme.pagePadding)
                        .padding(.bottom, 28)
                        .transition(transition)
                        .task(id: message) {
                            try? await Task.sleep(for: .seconds(2.6))
                            guard !Task.isCancelled else { return }

                            if reduceMotion {
                                toast.dismiss()
                            } else {
                                withAnimation(.snappy) {
                                    toast.dismiss()
                                }
                            }
                        }
                }
            }
            .animation(reduceMotion ? nil : Animation.snappy, value: toast.message)
    }

    private var transition: AnyTransition {
        reduceMotion
            ? .opacity
            : .move(edge: .bottom).combined(with: .opacity)
    }
}

extension View {
    func toastOverlay() -> some View {
        modifier(ToastOverlayModifier())
    }
}
