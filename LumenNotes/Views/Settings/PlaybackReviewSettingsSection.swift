import SwiftUI

struct PlaybackReviewSettingsSection: View {
    @AppStorage(PreferenceKeys.playbackPosition)
    private var playbackPositionRaw = PreferenceKeys.defaultPlaybackPosition

    @AppStorage(PreferenceKeys.pauseOnScrub)
    private var pauseOnScrub = PreferenceKeys.defaultPauseOnScrub

    @AppStorage(PreferenceKeys.reviewInkHex)
    private var reviewInkHex = PreferenceKeys.defaultReviewInkHex

    @AppStorage(PreferenceKeys.reviewLayerDefaultVisible)
    private var reviewLayerDefaultVisible = PreferenceKeys.defaultReviewLayerVisible

    private var playbackPositionBinding: Binding<PlaybackControllerStyle> {
        Binding(
            get: { PlaybackControllerStyle(rawValue: playbackPositionRaw) ?? .bottom },
            set: { playbackPositionRaw = $0.rawValue }
        )
    }

    private var reviewInkBinding: Binding<Color> {
        Binding(
            get: { Color(hex: reviewInkHex) },
            set: { reviewInkHex = $0.hexString }
        )
    }

    var body: some View {
        Section {
            Picker("回放控制条默认位置", selection: playbackPositionBinding) {
                ForEach(PlaybackControllerStyle.allCases) { style in
                    Text(style.title)
                        .tag(style)
                }
            }
            .pickerStyle(.menu)

            Toggle("拖动进度条时自动暂停", isOn: $pauseOnScrub)

            ColorPicker(
                "复习层默认颜色",
                selection: reviewInkBinding,
                supportsOpacity: false
            )

            Toggle("默认显示复习层", isOn: $reviewLayerDefaultVisible)
        } header: {
            Text("回放与复习")
        } footer: {
            Text("回放位置会实时改变 Player。复习层颜色作用于新墨迹与 Mock 批注；已生成的复习层快照保留生成时的颜色。")
        }
    }
}
