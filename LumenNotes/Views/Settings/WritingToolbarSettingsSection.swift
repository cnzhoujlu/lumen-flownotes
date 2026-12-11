import SwiftUI

struct WritingToolbarSettingsSection: View {
    @AppStorage(PreferenceKeys.toolbarPosition)
    private var toolbarPositionRaw = PreferenceKeys.defaultToolbarPosition

    @AppStorage(PreferenceKeys.toolbarMode)
    private var toolbarModeRaw = PreferenceKeys.defaultToolbarMode

    @AppStorage(PreferenceKeys.toolbarDraggable)
    private var toolbarDraggable = PreferenceKeys.defaultToolbarDraggable

    @AppStorage(PreferenceKeys.doubleTapCanvasAction)
    private var doubleTapRaw = PreferenceKeys.defaultDoubleTapCanvasAction

    @AppStorage(PreferenceKeys.pencilDoubleTapAction)
    private var pencilDoubleTapRaw = PreferenceKeys.defaultPencilDoubleTapAction

    @AppStorage(PreferenceKeys.palmRejectionEnabled)
    private var palmRejectionEnabled = PreferenceKeys.defaultPalmRejectionEnabled

    private var toolbarPositionBinding: Binding<ToolbarPositionPreference> {
        Binding(
            get: { ToolbarPositionPreference(rawValue: toolbarPositionRaw) ?? .bottom },
            set: { toolbarPositionRaw = $0.rawValue }
        )
    }

    private var toolbarModeBinding: Binding<ToolbarModePreference> {
        Binding(
            get: { ToolbarModePreference(rawValue: toolbarModeRaw) ?? .full },
            set: { toolbarModeRaw = $0.rawValue }
        )
    }

    private var doubleTapBinding: Binding<DoubleTapCanvasAction> {
        Binding(
            get: { DoubleTapCanvasAction(rawValue: doubleTapRaw) ?? .none },
            set: { doubleTapRaw = $0.rawValue }
        )
    }

    private var pencilDoubleTapBinding: Binding<PencilDoubleTapAction> {
        Binding(
            get: { PencilDoubleTapAction(rawValue: pencilDoubleTapRaw) ?? .none },
            set: { pencilDoubleTapRaw = $0.rawValue }
        )
    }

    var body: some View {
        Section {
            Picker("默认工具栏位置", selection: toolbarPositionBinding) {
                ForEach(ToolbarPositionPreference.allCases) { position in
                    Text(position.title)
                        .tag(position)
                }
            }
            .pickerStyle(.menu)

            Picker("工具栏形态", selection: toolbarModeBinding) {
                ForEach(ToolbarModePreference.allCases) { mode in
                    Text(mode.title)
                        .tag(mode)
                }
            }
            .pickerStyle(.menu)

            Toggle("允许拖拽工具栏", isOn: $toolbarDraggable)

            Picker("双击画布操作", selection: doubleTapBinding) {
                ForEach(DoubleTapCanvasAction.allCases) { action in
                    Text(action.title)
                        .tag(action)
                }
            }
            .pickerStyle(.menu)

            Picker("Apple Pencil 双击", selection: pencilDoubleTapBinding) {
                ForEach(PencilDoubleTapAction.allCases) { action in
                    Text(action.title)
                        .tag(action)
                }
            }
            .pickerStyle(.menu)

            Toggle("防误触（仅 Pencil 书写）", isOn: $palmRejectionEnabled)
        } header: {
            Text("书写与工具栏")
        } footer: {
            Text("工具栏位置、形态与手势会下发到 Writing。防误触开启后手指不产生墨迹；手指滚动画布由 PencilKit 原生滚动/缩放处理。")
        }
    }
}
