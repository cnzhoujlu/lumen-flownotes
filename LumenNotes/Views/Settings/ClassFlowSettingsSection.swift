import SwiftUI

struct ClassFlowSettingsSection: View {
    @AppStorage(PreferenceKeys.classFlowMarkerShortcut)
    private var markerShortcutRaw = PreferenceKeys.defaultClassFlowMarkerShortcut

    @AppStorage(PreferenceKeys.classFlowDefaultMarker)
    private var defaultMarkerRaw = PreferenceKeys.defaultClassFlowDefaultMarker

    @AppStorage(PreferenceKeys.classFlowHapticsEnabled)
    private var classFlowHapticsEnabled = PreferenceKeys.defaultClassFlowHapticsEnabled

    private var markerShortcutBinding: Binding<ClassFlowMarkerShortcut> {
        Binding(
            get: { ClassFlowMarkerShortcut(rawValue: markerShortcutRaw) ?? .pencilDoubleTap },
            set: { markerShortcutRaw = $0.rawValue }
        )
    }

    private var defaultMarkerBinding: Binding<ManualMarkerKind> {
        Binding(
            get: { ManualMarkerKind(rawValue: defaultMarkerRaw) ?? .focus },
            set: { defaultMarkerRaw = $0.rawValue }
        )
    }

    var body: some View {
        Section {
            Picker("标记快捷方式", selection: markerShortcutBinding) {
                ForEach(ClassFlowMarkerShortcut.allCases) { shortcut in
                    Text(shortcut.title)
                        .tag(shortcut)
                }
            }
            .pickerStyle(.menu)

            Picker("标记默认类型", selection: defaultMarkerBinding) {
                ForEach(ManualMarkerKind.allCases) { marker in
                    Label(marker.title, systemImage: marker.symbol)
                        .tag(marker)
                }
            }
            .pickerStyle(.menu)

            Toggle("ClassFlow 标记触觉反馈", isOn: $classFlowHapticsEnabled)
        } header: {
            Text("ClassFlow")
        } footer: {
            Text("有进行中的 ClassFlow 时，快捷方式优先于书写手势设置。音频、真实事件追踪与硬件回调仍为 Mock。")
        }
    }
}
