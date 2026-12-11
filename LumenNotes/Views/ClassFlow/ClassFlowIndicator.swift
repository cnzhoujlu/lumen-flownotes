import SwiftUI

struct ClassFlowIndicator: View {
    @ObservedObject var state: DrawingState
    @EnvironmentObject private var sessionState: SessionState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if sessionState.isLiveSession {
            Button {
                sessionState.isActivePopoverPresented.toggle()
                sessionState.isLayerPanelPresented = false
            } label: {
                icon
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                sessionState.phase == .active ? "ClassFlow 正在记录" : "ClassFlow 已暂停"
            )
            .accessibilityHint("打开课堂记录控制面板")
        }
    }

    @ViewBuilder
    private var icon: some View {
        let base = Image(systemName: "waveform.circle.fill")
            .font(.system(size: 19, weight: .semibold))
            .foregroundStyle(
                sessionState.phase == .active ? Color.red : Color.secondary
            )

        if sessionState.phase == .active, !state.isWriting, !reduceMotion {
            base
                .phaseAnimator([false, true]) { content, phase in
                    content
                        .opacity(phase ? 1 : 0.78)
                        .scaleEffect(phase ? 1 : 0.97)
                } animation: { _ in
                    .easeInOut(duration: 1.6)
                }
        } else {
            base
        }
    }
}
