import SwiftUI
import UIKit

struct ClassFlowLayerPanel: View {
    let mode: LayerPanelMode

    @EnvironmentObject private var sessionState: SessionState

    private var title: String {
        mode == .writing ? "复习图层" : "图层管理"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                Button {
                    sessionState.isLayerPanelPresented = false
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .frame(width: 32, height: 32)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("关闭图层面板")
            }

            Divider()

            layerToggle(
                title: "课堂墨迹",
                symbol: "pencil.tip",
                color: Color(hex: "#365B69"),
                isOn: Binding(
                    get: { sessionState.layerVisibility.classroomInk },
                    set: { sessionState.layerVisibility.classroomInk = $0 }
                ),
                enabled: mode != .writing,
                note: mode == .writing ? "课堂基础层，书写时不可单独隐藏" : nil
            )

            layerToggle(
                title: "复习批注",
                symbol: "pencil.and.scribble",
                color: Color(hex: "#203A72"),
                isOn: Binding(
                    get: { sessionState.layerVisibility.reviewInk },
                    set: { sessionState.layerVisibility.reviewInk = $0 }
                ),
                enabled: true,
                note: nil
            )

            layerToggle(
                title: "荧光笔高亮",
                symbol: "highlighter",
                color: Color(hex: "#C58B2A"),
                isOn: Binding(
                    get: { sessionState.layerVisibility.highlights },
                    set: { sessionState.layerVisibility.highlights = $0 }
                ),
                enabled: mode != .writing,
                note: mode == .writing ? "随课堂墨迹记录，回放中可独立控制" : nil
            )

            if mode == .writing {
                Text("课堂墨迹与荧光笔属于底层 PencilKit 画布；复习批注以静态叠加层显示，不影响 60Hz 书写。")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(width: 300)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
        }
    }

    private var subtitle: String {
        switch mode {
        case .writing: "复习批注默认叠加在课堂墨迹上"
        case .review: "只读预览的三条独立图层"
        case .playback: "回放与复习书写时的三条独立图层"
        }
    }

    @ViewBuilder
    private func layerToggle(
        title: String,
        symbol: String,
        color: Color,
        isOn: Binding<Bool>,
        enabled: Bool,
        note: String?
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Toggle(isOn: isOn) {
                Label {
                    Text(title)
                        .font(.subheadline)
                } icon: {
                    Image(systemName: symbol)
                        .foregroundStyle(color)
                }
            }
            .toggleStyle(.switch)
            .disabled(!enabled)
            .opacity(enabled ? 1 : 0.5)

            if let note {
                Text(note)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .padding(.leading, 28)
            }
        }
    }
}
