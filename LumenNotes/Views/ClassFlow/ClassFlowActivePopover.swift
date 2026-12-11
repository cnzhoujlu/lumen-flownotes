import SwiftUI
import UIKit

struct ClassFlowActivePopover: View {
    @EnvironmentObject private var sessionState: SessionState
    @State private var feedback: String?

    var body: some View {
        if sessionState.isLiveSession {
            VStack(alignment: .leading, spacing: 14) {
                header
                Divider()
                transportRow
                Divider()
                markerSection

                if let feedback {
                    Text(feedback)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .transition(.opacity)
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
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 7) {
                Circle()
                    .fill(sessionState.phase == .active ? Color.red : Color.secondary)
                    .frame(width: 7, height: 7)

                Text(sessionState.activeSession?.courseName ?? "ClassFlow")
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)

                Spacer(minLength: 8)

                Text(sessionState.phase == .active ? "正在记录" : "已暂停")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(sessionState.elapsedText(at: context.date))
                    .font(.system(size: 24, weight: .medium, design: .monospaced))
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText())
            }

            Text(sessionState.activeSession?.title ?? "课堂现场")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    private var transportRow: some View {
        HStack(spacing: 8) {
            Button {
                sessionState.togglePause()
                feedback = sessionState.phase == .paused ? "记录已暂停" : "继续记录"
            } label: {
                Label(
                    sessionState.phase == .paused ? "继续记录" : "暂停记录",
                    systemImage: sessionState.phase == .paused ? "play.circle" : "pause.circle"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.regular)

            Button(role: .destructive) {
                sessionState.requestEnd()
            } label: {
                Label("结束课堂", systemImage: "stop.circle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.regular)
        }
    }

    private var markerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("人工标记")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 7) {
                ForEach(ManualMarkerKind.allCases) { kind in
                    Button {
                        sessionState.mark(kind)
                        LumenHaptics.classFlowImpact()
                        feedback = "已标记「\(kind.title)」"
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: kind.symbol)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Color(hex: kind.colorHex))

                            Text(kind.title)
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(.primary)

                            if sessionState.markerCount(for: kind) > 0 {
                                Text("\(sessionState.markerCount(for: kind))")
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(hex: kind.colorHex).opacity(0.09))
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(
                                    Color(hex: kind.colorHex).opacity(0.22),
                                    lineWidth: 1
                                )
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("标记\(kind.title)")
                }
            }
        }
    }
}
