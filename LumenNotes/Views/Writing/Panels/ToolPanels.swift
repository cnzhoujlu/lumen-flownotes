import SwiftUI
import UIKit

struct ToolPanelHost: View {
    @ObservedObject var state: DrawingState
    let onMoreTool: (MoreTool) -> Void

    var body: some View {
        Group {
            if let tool = state.expandedTool {
                switch tool {
                case .pen:
                    PenPanel(state: state)
                case .eraser:
                    EraserPanel(state: state)
                case .lasso:
                    LassoPanel(state: state)
                case .shapes:
                    ShapePanel(state: state)
                case .more:
                    MoreToolsPanel(state: state, onMoreTool: onMoreTool)
                default:
                    EmptyView()
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
                }
        }
    }
}

private struct PenPanel: View {
    @ObservedObject var state: DrawingState
    @State private var showWidthSlider = false

    private let widthValues: [CGFloat] = [3, 6, 12]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(BrushKind.allCases) { brush in
                        PanelIconButton(
                            symbol: brush.symbol,
                            title: brush.title,
                            isSelected: state.brush == brush,
                            accent: state.color
                        ) {
                            state.setBrush(brush)
                            showWidthSlider = false
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                Text("粗细")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    ForEach(widthValues.indices, id: \.self) { index in
                        let value = widthValues[index]

                        Button {
                            if state.widthPreset == index {
                                showWidthSlider.toggle()
                            } else {
                                state.setWidthPreset(index, value: value)
                                showWidthSlider = false
                            }
                        } label: {
                            Circle()
                                .fill(state.color)
                                .frame(width: 8 + value * 0.8, height: 8 + value * 0.8)
                                .frame(width: 32, height: 32)
                                .overlay {
                                    Circle()
                                        .strokeBorder(
                                            state.widthPreset == index ? state.color : Color.clear,
                                            lineWidth: 1.5
                                        )
                                        .frame(width: 30, height: 30)
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("线宽 \(Int(value))")
                    }
                }

            }

            if showWidthSlider {
                HStack(spacing: 10) {
                    Slider(value: $state.width, in: 1...24)
                    Text("\(Int(state.width))")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .frame(width: 26)
                }
            }

            HStack(spacing: 10) {
                Text("颜色")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ColorSwatchRow(
                            selectedHex: state.colorHex,
                            accent: state.color
                        ) { hex in
                            state.setColor(hex)
                        }

                        ColorPicker(
                            "",
                            selection: Binding(
                                get: { state.color },
                                set: { state.colorHex = $0.hexString }
                            ),
                            supportsOpacity: false
                        )
                        .labelsHidden()
                        .frame(width: 28, height: 28)
                        .accessibilityLabel("自定义颜色")
                    }
                }
            }
        }
    }
}

private struct EraserPanel: View {
    @ObservedObject var state: DrawingState

    private let sizes: [CGFloat] = [6, 12, 20]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ForEach(EraserMode.allCases) { mode in
                    PanelTextButton(
                        title: mode.title,
                        isSelected: state.eraserMode == mode,
                        accent: state.color
                    ) {
                        state.eraserMode = mode
                    }
                }
            }

            HStack(alignment: .top, spacing: 8) {
                Text("保留")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(BrushKind.allCases) { brush in
                            PanelTextButton(
                                title: brush.title,
                                isSelected: state.eraserExcludedBrushes.contains(brush),
                                accent: state.color
                            ) {
                                state.toggleEraserPreserve(brush)
                            }
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                Text("大小")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    ForEach(sizes.indices, id: \.self) { index in
                        let value = sizes[index]

                        Button {
                            state.eraserSize = value
                        } label: {
                            Circle()
                                .fill(Color.primary.opacity(0.72))
                                .frame(width: 8 + value * 0.65, height: 8 + value * 0.65)
                                .frame(width: 32, height: 32)
                                .overlay {
                                    Circle()
                                        .strokeBorder(
                                            state.eraserSize == value ? state.color : Color.clear,
                                            lineWidth: 1.5
                                        )
                                        .frame(width: 30, height: 30)
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("橡皮大小 \(Int(value))")
                    }
                }
            }
        }
    }
}

private struct LassoPanel: View {
    @ObservedObject var state: DrawingState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                ForEach(LassoMode.allCases) { mode in
                    PanelTextButton(
                        title: mode.title,
                        isSelected: state.lassoMode == mode,
                        accent: state.color
                    ) {
                        state.lassoMode = mode
                    }
                }
            }

            HStack(spacing: 8) {
                ForEach(LassoFilter.allCases) { filter in
                    PanelTextButton(
                        title: filter.title,
                        isSelected: state.lassoFilter == filter,
                        accent: state.color
                    ) {
                        state.lassoFilter = filter
                    }
                }
            }
        }
    }
}

private struct ShapePanel: View {
    @ObservedObject var state: DrawingState

    private let widths: [CGFloat] = [1, 2, 4, 6]

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 5) {
                ForEach(ArrowKind.allCases) { arrow in
                    PanelIconButton(
                        symbol: arrow.symbol,
                        title: arrow.title,
                        isSelected: state.usesArrowForInsertion && state.arrowKind == arrow,
                        accent: state.color
                    ) {
                        state.selectArrow(arrow)
                    }
                }

                Spacer(minLength: 8)

                PanelTextButton(
                    title: state.shapeFillEnabled ? "填充" : "描边",
                    isSelected: state.shapeFillEnabled,
                    accent: state.color
                ) {
                    state.shapeFillEnabled.toggle()
                }

                Menu {
                    ForEach(widths, id: \.self) { width in
                        Button("\(Int(width)) pt") {
                            state.shapeLineWidth = width
                        }
                    }
                } label: {
                    Image(systemName: "lineweight")
                        .frame(width: 30, height: 30)
                }
                .accessibilityLabel("线宽")
            }

            HStack(spacing: 5) {
                ForEach(ShapeKind.allCases) { shape in
                    PanelIconButton(
                        symbol: shape.symbol,
                        title: shape.title,
                        isSelected: !state.usesArrowForInsertion && state.shapeKind == shape,
                        accent: state.color
                    ) {
                        state.selectShape(shape)
                    }
                }

                Spacer(minLength: 8)

                Menu {
                    Button("0 pt") { state.shapeCornerRadius = 0 }
                    Button("8 pt") { state.shapeCornerRadius = 8 }
                    Button("16 pt") { state.shapeCornerRadius = 16 }
                    Button("24 pt") { state.shapeCornerRadius = 24 }
                } label: {
                    Image(systemName: "square.dashed")
                        .frame(width: 30, height: 30)
                }
                .accessibilityLabel("圆角")

                Button {
                    state.linePattern = state.linePattern == .solid ? .dashed : .solid
                } label: {
                    Image(systemName: state.linePattern == .solid ? "line.diagonal" : "line.diagonal.arrow")
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("切换实线或虚线")
            }

            HStack(spacing: 8) {
                ColorSwatchRow(
                    selectedHex: state.colorHex,
                    accent: state.color
                ) { hex in
                    state.setColor(hex)
                }
                Spacer(minLength: 4)
                Menu {
                    Button("矩形") { state.selectShape(.rectangle) }
                    Button("椭圆") { state.selectShape(.ellipse) }
                } label: {
                    Label("图形", systemImage: "square.on.circle")
                }
                .font(.caption)
            }
        }
    }
}

private struct MoreToolsPanel: View {
    @ObservedObject var state: DrawingState
    let onMoreTool: (MoreTool) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(MoreTool.allCases) { tool in
                    Button {
                        state.expandedTool = nil
                        onMoreTool(tool)
                    } label: {
                        VStack(spacing: 7) {
                            Image(systemName: tool.symbol)
                                .font(.system(size: 17, weight: .medium))
                            Text(tool.title)
                                .font(.caption2)
                                .lineLimit(1)
                        }
                        .frame(width: 66, height: 64)
                        .background {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(
                                    tool == .laser && state.isLaserActive
                                        ? state.color.opacity(0.14)
                                        : Color.primary.opacity(0.035)
                                )
                        }
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.primary)
                    .accessibilityLabel(tool.title)
                }
            }
        }
    }
}

private struct PanelIconButton: View {
    let symbol: String
    let title: String
    let isSelected: Bool
    let accent: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(isSelected ? accent : Color.primary.opacity(0.72))
                .frame(width: 34, height: 34)
                .background {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(isSelected ? accent.opacity(0.14) : Color.clear)
                }
        }
        .buttonStyle(.plain)
        .help(title)
        .accessibilityLabel(title)
    }
}

private struct PanelTextButton: View {
    let title: String
    let isSelected: Bool
    let accent: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(isSelected ? accent : Color.primary.opacity(0.78))
                .padding(.horizontal, 10)
                .frame(height: 30)
                .background {
                    Capsule()
                        .fill(isSelected ? accent.opacity(0.14) : Color.primary.opacity(0.035))
                }
        }
        .buttonStyle(.plain)
        .accessibilityValue(isSelected ? "已选中" : "")
    }
}

private struct ColorSwatchRow: View {
    let selectedHex: String
    let accent: Color
    let onSelect: (String) -> Void

    var body: some View {
        HStack(spacing: 7) {
            ForEach(DrawingState.presetColors, id: \.self) { hex in
                Button {
                    onSelect(hex)
                } label: {
                    Circle()
                        .fill(Color(hex: hex))
                        .frame(width: 23, height: 23)
                        .overlay {
                            Circle()
                                .strokeBorder(
                                    selectedHex == hex ? accent : Color.white.opacity(0.55),
                                    lineWidth: selectedHex == hex ? 2 : 1
                                )
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("颜色 \(hex)")
            }
        }
    }
}
