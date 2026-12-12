import SwiftUI
import UIKit

struct PaperStylePicker: View {
    @ObservedObject var state: DrawingState
    let onSelect: (PaperStyle) -> Void
    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.adaptive(minimum: 132), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(PaperStyle.allCases) { style in
                        Button {
                            onSelect(style)
                            dismiss()
                        } label: {
                            VStack(spacing: 8) {
                                PaperBackgroundView(style: style)
                                    .frame(height: 116)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .strokeBorder(
                                                state.paperStyle == style
                                                    ? state.color
                                                    : Color.primary.opacity(0.10),
                                                lineWidth: state.paperStyle == style ? 2 : 0.7
                                            )
                                    }

                                HStack(spacing: 5) {
                                    Image(systemName: style.symbol)
                                        .font(.caption)
                                    Text(style.title)
                                        .font(.caption.weight(.medium))
                                }
                                .foregroundStyle(
                                    state.paperStyle == style ? state.color : Color.primary
                                )
                            }
                            .padding(7)
                            .background(
                                state.paperStyle == style
                                    ? state.color.opacity(0.10)
                                    : Color.clear,
                                in: RoundedRectangle(cornerRadius: 13, style: .continuous)
                            )
                            .contentShape(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(style.title)
                    }
                }
                .padding(16)
            }
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .navigationTitle("纸张背景")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

struct WritingTimerOverlay: View {
    @ObservedObject var controller: WritingTimerController
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "timer")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(controller.isRunning ? Color.red : Color.secondary)

            Text(controller.display)
                .font(.system(size: 17, weight: .semibold, design: .monospaced))
                .monospacedDigit()

            Button {
                controller.toggle()
            } label: {
                Image(systemName: controller.isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 12, weight: .bold))
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(controller.isRunning ? "暂停计时" : "开始计时")

            Button {
                controller.reset()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 12, weight: .semibold))
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("重置计时")

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .frame(width: 26, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("关闭计时器")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: Capsule()
        )
        .overlay {
            Capsule()
                .strokeBorder(Color.primary.opacity(0.10), lineWidth: 0.7)
        }
    }
}
