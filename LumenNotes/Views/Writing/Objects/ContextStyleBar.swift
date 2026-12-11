import SwiftUI
import UIKit

struct ContextStyleBar: View {
    @ObservedObject var state: DrawingState
    let canvasSize: CGSize

    var body: some View {
        if let object = state.selectedObject {
            let width = min(460, max(250, canvasSize.width - 24))
            let height: CGFloat = 46
            let frame = object.frame
            let showAbove = frame.minY > 70
            let x = min(
                max(frame.midX, width / 2 + 10),
                max(width / 2 + 10, canvasSize.width - width / 2 - 10)
            )
            let y = showAbove
                ? max(height / 2 + 10, frame.minY - 32)
                : min(canvasSize.height - height / 2 - 10, frame.maxY + 32)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    controls(for: object)
                }
                .padding(.horizontal, 8)
            }
            .frame(width: width, height: height)
            .background {
                Capsule()
                    .fill(Color(uiColor: .secondarySystemGroupedBackground))
                    .overlay {
                        Capsule()
                            .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
                    }
            }
            .position(x: x, y: y)
        }
    }

    @ViewBuilder
    private func controls(for object: CanvasObject) -> some View {
        switch object.kind {
        case .shape, .arrow:
            shapeControls(object)
        case .text:
            textControls(object)
        case .image:
            imageControls(object)
        }

        Divider()
            .frame(height: 20)
            .padding(.horizontal, 2)

        StyleIconButton(symbol: "square.3.layers.3d.top.filled", title: "置顶") {
            state.bringSelectedToFront()
        }

        StyleIconButton(symbol: "square.3.layers.3d.bottom.filled", title: "置底") {
            state.sendSelectedToBack()
        }

        StyleIconButton(symbol: "trash", title: "删除", isActive: false) {
            state.deleteSelected()
        }
    }

    @ViewBuilder
    private func shapeControls(_ object: CanvasObject) -> some View {
        ContextColorSwatches(selectedHex: object.style.strokeHex) { hex in
            state.updateSelectedObject { $0.style.strokeHex = hex }
        }

        if case .shape = object.kind {
            StyleIconButton(
                symbol: object.style.fillEnabled ? "square.fill" : "square",
                title: "填充",
                isActive: object.style.fillEnabled
            ) {
                state.updateSelectedObject { $0.style.fillEnabled.toggle() }
            }
        }

        Menu {
            ForEach([1.0, 2.0, 3.0, 4.0, 6.0, 8.0], id: \.self) { width in
                Button("\(Int(width)) pt") {
                    state.updateSelectedObject { $0.style.lineWidth = width }
                }
            }
        } label: {
            StyleMenuLabel(symbol: "lineweight")
        }

        StyleIconButton(
            symbol: object.style.linePattern == .solid ? "line.diagonal" : "line.diagonal.arrow",
            title: "实线 / 虚线",
            isActive: object.style.linePattern == .dashed
        ) {
            state.updateSelectedObject {
                $0.style.linePattern = $0.style.linePattern == .solid ? .dashed : .solid
            }
        }

        if case .shape = object.kind {
            Menu {
                ForEach([0.0, 8.0, 16.0, 24.0], id: \.self) { radius in
                    Button("圆角 \(Int(radius))") {
                        state.updateSelectedObject { $0.style.cornerRadius = radius }
                    }
                }
            } label: {
                StyleMenuLabel(symbol: "square.dashed")
            }
        }
    }

    @ViewBuilder
    private func textControls(_ object: CanvasObject) -> some View {
        StyleIconButton(symbol: "keyboard", title: "编辑文字") {
            state.beginTextEditing(object.id)
        }

        Menu {
            ForEach(FontDesignKind.allCases) { design in
                Button(design.title) {
                    state.updateSelectedObject { $0.style.fontDesign = design }
                }
            }
        } label: {
            StyleMenuLabel(symbol: "textformat")
        }

        Menu {
            ForEach([14.0, 18.0, 22.0, 28.0, 36.0], id: \.self) { size in
                Button("\(Int(size)) pt") {
                    state.updateSelectedObject { $0.style.fontSize = size }
                }
            }
        } label: {
            StyleMenuLabel(symbol: "textformat.size")
        }

        StyleIconButton(
            symbol: "bold",
            title: "加粗",
            isActive: object.style.isBold
        ) {
            state.updateSelectedObject { $0.style.isBold.toggle() }
        }

        StyleIconButton(
            symbol: "italic",
            title: "斜体",
            isActive: object.style.isItalic
        ) {
            state.updateSelectedObject { $0.style.isItalic.toggle() }
        }

        StyleIconButton(
            symbol: "underline",
            title: "下划线",
            isActive: object.style.isUnderlined
        ) {
            state.updateSelectedObject { $0.style.isUnderlined.toggle() }
        }

        Menu {
            ForEach(TextAlignmentKind.allCases) { alignment in
                Button(alignment.title) {
                    state.updateSelectedObject { $0.style.alignment = alignment }
                }
            }
        } label: {
            StyleMenuLabel(symbol: "text.alignleft")
        }

        ContextColorSwatches(selectedHex: object.style.textHex) { hex in
            state.updateSelectedObject { $0.style.textHex = hex }
        }

        StyleIconButton(
            symbol: object.style.textBackgroundEnabled ? "rectangle.fill" : "rectangle",
            title: "背景填充",
            isActive: object.style.textBackgroundEnabled
        ) {
            state.updateSelectedObject { $0.style.textBackgroundEnabled.toggle() }
        }
    }

    @ViewBuilder
    private func imageControls(_ object: CanvasObject) -> some View {
        Menu {
            ForEach(ImageCropAspect.allCases) { aspect in
                Button(aspect.title) {
                    state.updateSelectedObject { current in
                        current.style.cropAspect = aspect
                        switch aspect {
                        case .original, .landscape:
                            current.size.height = max(80, current.size.width * 0.72)
                        case .square:
                            current.size.height = current.size.width
                        case .portrait:
                            current.size.height = current.size.width * 4 / 3
                        }
                    }
                }
            }
        } label: {
            StyleMenuLabel(symbol: "crop")
        }

        Menu {
            ForEach([1.0, 0.8, 0.6, 0.4], id: \.self) { value in
                Button("\(Int(value * 100))%") {
                    state.updateSelectedObject { $0.style.opacity = value }
                }
            }
        } label: {
            StyleMenuLabel(symbol: "circle.lefthalf.filled")
        }

        Menu {
            ForEach([0.0, 8.0, 16.0, 24.0], id: \.self) { radius in
                Button("圆角 \(Int(radius))") {
                    state.updateSelectedObject { $0.style.cornerRadius = radius }
                }
            }
        } label: {
            StyleMenuLabel(symbol: "square.dashed")
        }
    }
}

private struct ContextColorSwatches: View {
    let selectedHex: String
    let onSelect: (String) -> Void

    var body: some View {
        HStack(spacing: 6) {
            ForEach(DrawingState.presetColors, id: \.self) { hex in
                Button {
                    onSelect(hex)
                } label: {
                    Circle()
                        .fill(Color(hex: hex))
                        .frame(width: 20, height: 20)
                        .overlay {
                            Circle()
                                .strokeBorder(
                                    selectedHex == hex ? Color.primary : Color.white.opacity(0.7),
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

private struct StyleIconButton: View {
    let symbol: String
    let title: String
    var isActive = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(isActive ? Color.accentColor : Color.primary.opacity(0.78))
                .frame(width: 30, height: 30)
                .background {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(isActive ? Color.accentColor.opacity(0.12) : Color.clear)
                }
        }
        .buttonStyle(.plain)
        .help(title)
        .accessibilityLabel(title)
    }
}

private struct StyleMenuLabel: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Color.primary.opacity(0.78))
            .frame(width: 30, height: 30)
    }
}
