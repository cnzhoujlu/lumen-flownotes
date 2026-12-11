import SwiftUI
import UIKit

enum PlaybackToolbarMetrics {
    static let height: CGFloat = 52
}

struct PlaybackPlayerHost: View {
    let session: ClassFlowSession
    let safeArea: EdgeInsets
    let onClose: () -> Void

    @EnvironmentObject private var sessionState: SessionState
    @AppStorage(PreferenceKeys.playbackPosition)
    private var playbackPositionRaw = PreferenceKeys.defaultPlaybackPosition

    private var playerStyle: PlaybackControllerStyle {
        PlaybackControllerStyle(rawValue: playbackPositionRaw) ?? .bottom
    }

    var body: some View {
        switch playerStyle {
        case .bottom:
            VStack {
                Spacer(minLength: 0)
                PlaybackBottomBar(session: session, onClose: onClose)
                    .padding(.horizontal, 12)
                    .padding(.bottom, PlaybackToolbarMetrics.height + safeArea.bottom + 10)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .side:
            HStack {
                Spacer(minLength: 0)
                PlaybackSideRail()
                    .padding(.trailing, 4)
                    .padding(.vertical, 84)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .top:
            EmptyView()
        }
    }
}

struct PlaybackBottomBar: View {
    let session: ClassFlowSession
    let onClose: () -> Void

    @EnvironmentObject private var sessionState: SessionState
    @AppStorage(PreferenceKeys.playbackPosition)
    private var playbackPositionRaw = PreferenceKeys.defaultPlaybackPosition
    @AppStorage(PreferenceKeys.pauseOnScrub)
    private var pauseOnScrub = PreferenceKeys.defaultPauseOnScrub

    @State private var wasPlayingBeforeScrub = false

    private let speeds: [Double] = [0.5, 1, 1.5, 2]

    var body: some View {
        HStack(spacing: 9) {
            Button {
                sessionState.togglePlayback()
            } label: {
                Image(systemName: sessionState.playback.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(sessionState.playback.isPlaying ? "暂停" : "播放")

            Text(sessionState.playbackTimeText())
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .leading)

            Slider(
                value: Binding(
                    get: { sessionState.playback.progress },
                    set: { sessionState.scrubPlayback(to: $0) }
                ),
                in: 0...1,
                onEditingChanged: handleScrubEditing
            )
            .tint(session.color)
            .accessibilityLabel("回放进度")

            Text(sessionState.playbackTotalTimeText())
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .trailing)

            Menu {
                ForEach(speeds, id: \.self) { speed in
                    Button(speedLabel(speed)) {
                        sessionState.setPlaybackSpeed(speed)
                    }
                }
            } label: {
                Text(speedLabel(sessionState.playback.speed))
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .frame(width: 34, height: 32)
            }
            .accessibilityLabel("回放倍速")

            Button {
                playbackPositionRaw = PlaybackControllerStyle.side.rawValue
                LumenHaptics.impact(.light)
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("收起为侧边极简条")

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .semibold))
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("关闭回放")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background {
            Capsule()
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        }
        .overlay {
            Capsule()
                .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
        }
    }

    private func handleScrubEditing(_ editing: Bool) {
        guard pauseOnScrub else { return }

        if editing {
            wasPlayingBeforeScrub = sessionState.playback.isPlaying
            sessionState.playback.isPlaying = false
        } else if wasPlayingBeforeScrub {
            sessionState.playback.isPlaying = true
            wasPlayingBeforeScrub = false
        }
    }

    private func speedLabel(_ speed: Double) -> String {
        if speed.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(speed))x"
        }
        return "\(speed)x"
    }
}

struct PlaybackSideRail: View {
    @EnvironmentObject private var sessionState: SessionState
    @AppStorage(PreferenceKeys.playbackPosition)
    private var playbackPositionRaw = PreferenceKeys.defaultPlaybackPosition

    var body: some View {
        GeometryReader { proxy in
            let height = max(1, proxy.size.height)
            let y = min(max(CGFloat(sessionState.playback.progress) * height, 8), height - 8)

            ZStack(alignment: .top) {
                Capsule()
                    .fill(Color(uiColor: .secondarySystemGroupedBackground))
                    .frame(width: 4)

                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 10, height: 10)
                    .position(x: proxy.size.width / 2, y: y)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                playbackPositionRaw = PlaybackControllerStyle.bottom.rawValue
                LumenHaptics.impact(.light)
            }
        }
        .frame(width: 44)
        .accessibilityElement()
        .accessibilityLabel("回放进度")
        .accessibilityValue("\(Int(sessionState.playback.progress * 100))%")
    }
}

struct PlaybackTopControls: View {
    let session: ClassFlowSession

    @EnvironmentObject private var sessionState: SessionState
    @AppStorage(PreferenceKeys.pauseOnScrub)
    private var pauseOnScrub = PreferenceKeys.defaultPauseOnScrub

    @State private var wasPlayingBeforeScrub = false

    private let speeds: [Double] = [0.5, 1, 1.5, 2]

    var body: some View {
        HStack(spacing: 7) {
            Button {
                sessionState.togglePlayback()
            } label: {
                Image(systemName: sessionState.playback.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(sessionState.playback.isPlaying ? "暂停" : "播放")

            Slider(
                value: Binding(
                    get: { sessionState.playback.progress },
                    set: { sessionState.scrubPlayback(to: $0) }
                ),
                in: 0...1,
                onEditingChanged: handleScrubEditing
            )
            .tint(session.color)
            .frame(width: 128)
            .accessibilityLabel("回放进度")

            Text(sessionState.playbackTimeText())
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(width: 34, alignment: .trailing)

            Menu {
                ForEach(speeds, id: \.self) { speed in
                    Button(speedLabel(speed)) {
                        sessionState.setPlaybackSpeed(speed)
                    }
                }
            } label: {
                Text(speedLabel(sessionState.playback.speed))
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .frame(width: 30, height: 30)
            }
            .accessibilityLabel("回放倍速")
        }
    }

    private func handleScrubEditing(_ editing: Bool) {
        guard pauseOnScrub else { return }

        if editing {
            wasPlayingBeforeScrub = sessionState.playback.isPlaying
            sessionState.playback.isPlaying = false
        } else if wasPlayingBeforeScrub {
            sessionState.playback.isPlaying = true
            wasPlayingBeforeScrub = false
        }
    }

    private func speedLabel(_ speed: Double) -> String {
        if speed.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(speed))x"
        }
        return "\(speed)x"
    }
}

struct PlaybackInkToolbar: View {
    @EnvironmentObject private var sessionState: SessionState

    var body: some View {
        HStack(spacing: 8) {
            Label("复习层", systemImage: "pencil.and.scribble")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            ForEach(ReviewInkTool.allCases) { tool in
                Button {
                    sessionState.reviewTool = tool
                } label: {
                    Image(systemName: tool.symbol)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(
                            sessionState.reviewTool == tool
                                ? Color(hex: "#203A72")
                                : Color.secondary
                        )
                        .frame(width: 40, height: 36)
                        .background {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(
                                    sessionState.reviewTool == tool
                                        ? Color(hex: "#203A72").opacity(0.10)
                                        : Color.clear
                                )
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tool.title)
            }

            Spacer(minLength: 0)

            Text("深蓝 · 独立图层")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 14)
        .frame(height: PlaybackToolbarMetrics.height)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.10), lineWidth: 1)
        }
    }
}
