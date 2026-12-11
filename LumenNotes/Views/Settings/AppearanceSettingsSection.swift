import SwiftUI

struct AppearanceSettingsSection: View {
    @AppStorage(PreferenceKeys.appearanceMode)
    private var appearanceModeRaw = PreferenceKeys.defaultAppearance

    @AppStorage(PreferenceKeys.materialStyle)
    private var materialStyleRaw = PreferenceKeys.defaultMaterial

    @AppStorage(PreferenceKeys.accentColorHex)
    private var accentColorHex = PreferenceKeys.defaultAccentHex

    @AppStorage(PreferenceKeys.appIcon)
    private var appIconRaw = PreferenceKeys.defaultAppIcon

    private var appearanceBinding: Binding<AppearanceMode> {
        Binding(
            get: { AppearanceMode(rawValue: appearanceModeRaw) ?? .system },
            set: { appearanceModeRaw = $0.rawValue }
        )
    }

    private var materialDowngradeBinding: Binding<Bool> {
        Binding(
            get: { MaterialStyle(rawValue: materialStyleRaw) == .matte },
            set: { materialStyleRaw = ($0 ? MaterialStyle.matte : .glass).rawValue }
        )
    }

    private var accentBinding: Binding<Color> {
        Binding(
            get: { Color(hex: accentColorHex) },
            set: { accentColorHex = $0.hexString }
        )
    }

    private var appIconBinding: Binding<SettingsAppIcon> {
        Binding(
            get: { SettingsAppIcon(rawValue: appIconRaw) ?? .lumen },
            set: { appIconRaw = $0.rawValue }
        )
    }

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 9) {
                Text("外观模式")
                    .font(.subheadline)

                Picker("外观模式", selection: appearanceBinding) {
                    ForEach(AppearanceMode.allCases) { mode in
                        Text(mode.title)
                            .tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
            .padding(.vertical, 3)

            Toggle("材质降级", isOn: materialDowngradeBinding)

            Text("开启后全局材质切换为不透明纯色背景，减少动态模糊与 GPU 合成开销。")
                .font(.caption)
                .foregroundStyle(.secondary)

            ColorPicker(
                "强调色",
                selection: accentBinding,
                supportsOpacity: false
            )

            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Text("应用图标")
                        .font(.subheadline)

                    Spacer()

                    Text(appIconBinding.wrappedValue.title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                LazyVGrid(
                    columns: Array(
                        repeating: GridItem(.flexible(), spacing: 10),
                        count: 4
                    ),
                    spacing: 10
                ) {
                    ForEach(SettingsAppIcon.allCases) { icon in
                        SettingsAppIconCard(
                            icon: icon,
                            isSelected: appIconBinding.wrappedValue == icon
                        ) {
                            appIconBinding.wrappedValue = icon
                        }
                    }
                }
            }
            .padding(.vertical, 4)
        } header: {
            Text("外观与风格")
        } footer: {
            Text("外观与强调色实时下发。应用图标当前为 Mock 预览，不写入系统 alternate icon。")
        }
    }
}
