import SwiftUI
import UIKit

enum WritingToolbarMetrics {
    static let buttonSize: CGFloat = 38
    static let spacing: CGFloat = 4
    static let padding: CGFloat = 8
    static let barThickness: CGFloat = 54
    static let margin: CGFloat = 12
    static let segmentGap: CGFloat = 8

    static func stripLength(for count: Int) -> CGFloat {
        guard count > 0 else { return 0 }
        return CGFloat(count) * buttonSize
            + CGFloat(max(0, count - 1)) * spacing
            + padding * 2
    }
}

enum ToolPanelMetrics {
    static func size(for tool: WritingTool, canvasSize: CGSize) -> CGSize {
        let width = min(560, max(300, canvasSize.width - 24))
        switch tool {
        case .pen:
            return CGSize(width: width, height: 214)
        case .eraser:
            return CGSize(width: width, height: 156)
        case .lasso:
            return CGSize(width: min(width, 360), height: 132)
        case .shapes:
            return CGSize(width: width, height: 178)
        case .more:
            return CGSize(width: min(width, 430), height: 150)
        default:
            return .zero
        }
    }
}

struct FloatingToolbar: View {
    @ObservedObject var state: DrawingState
    let accent: Color
    let canvasSize: CGSize
    let safeArea: EdgeInsets
    let onOpenAssets: () -> Void
    let onMoreTool: (MoreTool) -> Void

    @GestureState private var dragTranslation: CGSize = .zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @AppStorage(PreferenceKeys.toolbarPosition)
    private var toolbarPositionRaw = PreferenceKeys.defaultToolbarPosition

    @AppStorage(PreferenceKeys.toolbarMode)
    private var toolbarModeRaw = PreferenceKeys.defaultToolbarMode

    @AppStorage(PreferenceKeys.toolbarDraggable)
    private var toolbarDraggable = PreferenceKeys.defaultToolbarDraggable

    @AppStorage(PreferenceKeys.toolbarFreeX)
    private var toolbarFreeX = PreferenceKeys.defaultToolbarFreeX

    @AppStorage(PreferenceKeys.toolbarFreeY)
    private var toolbarFreeY = PreferenceKeys.defaultToolbarFreeY

    private var toolbarPosition: ToolbarPositionPreference {
        ToolbarPositionPreference(rawValue: toolbarPositionRaw) ?? .bottom
    }

    private var toolbarMode: ToolbarModePreference {
        ToolbarModePreference(rawValue: toolbarModeRaw) ?? .full
    }

    private var segments: [[WritingTool]] {
        switch toolbarMode {
        case .full:
            return [WritingTool.allCases]
        case .split:
            return [
                [.lasso, .pen, .eraser, .shapes],
                [.text, .image, .assets, .ruler, .more]
            ]
        case .minimal:
            return [[.lasso, .pen, .eraser, .shapes, .more]]
        }
    }

    private var horizontalLength: CGFloat {
        let lengths = segments.map { WritingToolbarMetrics.stripLength(for: $0.count) }
        return lengths.reduce(0, +) + CGFloat(max(0, segments.count - 1)) * WritingToolbarMetrics.segmentGap
    }

    private var verticalLength: CGFloat {
        horizontalLength
    }

    private var freeCenter: CGPoint {
        CGPoint(
            x: min(max(CGFloat(toolbarFreeX) * canvasSize.width, 0), canvasSize.width),
            y: min(max(CGFloat(toolbarFreeY) * canvasSize.height, 0), canvasSize.height)
        )
    }

    private var freeEdge: WritingToolbarEdge {
        let top = freeCenter.y - safeArea.top
        let bottom = canvasSize.height - safeArea.bottom - freeCenter.y
        let left = freeCenter.x - safeArea.leading
        let right = canvasSize.width - safeArea.trailing - freeCenter.x
        let distances: [(WritingToolbarEdge, CGFloat)] = [
            (.top, max(0, top)),
            (.bottom, max(0, bottom)),
            (.left, max(0, left)),
            (.right, max(0, right))
        ]
        return distances.min { $0.1 < $1.1 }?.0 ?? .bottom
    }

    private var resolvedEdge: WritingToolbarEdge {
        let base = toolbarPosition == .free ? freeEdge : state.toolbarEdge

        if base.isHorizontal,
           canvasSize.width < horizontalLength + 36 {
            return .left
        }
        return base
    }

    private var mainSize: CGSize {
        resolvedEdge.isHorizontal
            ? CGSize(width: horizontalLength, height: WritingToolbarMetrics.barThickness)
            : CGSize(width: WritingToolbarMetrics.barThickness, height: verticalLength)
    }

    private var restingCenter: CGPoint {
        let margin = WritingToolbarMetrics.margin
        let halfWidth = mainSize.width / 2
        let halfHeight = mainSize.height / 2
        let horizontalInset = margin + halfWidth
        let verticalInset = margin + halfHeight

        if toolbarPosition == .free {
            return CGPoint(
                x: min(max(freeCenter.x, halfWidth + 4), max(halfWidth + 4, canvasSize.width - halfWidth - 4)),
                y: min(max(freeCenter.y, halfHeight + 4), max(halfHeight + 4, canvasSize.height - halfHeight - 4))
            )
        }

        switch resolvedEdge {
        case .top:
            let x = min(
                max(canvasSize.width * state.toolbarFraction, horizontalInset),
                max(horizontalInset, canvasSize.width - horizontalInset)
            )
            return CGPoint(x: x, y: safeArea.top + verticalInset)

        case .bottom:
            let x = min(
                max(canvasSize.width * state.toolbarFraction, horizontalInset),
                max(horizontalInset, canvasSize.width - horizontalInset)
            )
            return CGPoint(
                x: x,
                y: max(safeArea.top + verticalInset, canvasSize.height - safeArea.bottom - verticalInset)
            )

        case .left:
            let y = min(
                max(canvasSize.height * state.toolbarFraction, safeArea.top + verticalInset),
                max(safeArea.top + verticalInset, canvasSize.height - safeArea.bottom - verticalInset)
            )
            return CGPoint(x: safeArea.leading + horizontalInset, y: y)

        case .right:
            let y = min(
                max(canvasSize.height * state.toolbarFraction, safeArea.top + verticalInset),
                max(safeArea.top + verticalInset, canvasSize.height - safeArea.bottom - verticalInset)
            )
            return CGPoint(
                x: max(
                    safeArea.leading + horizontalInset,
                    canvasSize.width - safeArea.trailing - horizontalInset
                ),
                y: y
            )
        }
    }

    private var panelInfo: (tool: WritingTool, size: CGSize)? {
        guard let tool = state.expandedTool,
              let size = panelSize(for: tool)
        else { return nil }
        return (tool, size)
    }

    private var assemblySize: CGSize {
        guard let panel = panelInfo?.size else { return mainSize }
        if resolvedEdge.isHorizontal {
            return CGSize(
                width: max(mainSize.width, panel.width),
                height: mainSize.height + panel.height
            )
        }
        return CGSize(
            width: mainSize.width + panel.width,
            height: max(mainSize.height, panel.height)
        )
    }

    private var assemblyRestingCenter: CGPoint {
        guard let panel = panelInfo?.size else { return restingCenter }

        switch resolvedEdge {
        case .top:
            return CGPoint(x: restingCenter.x, y: restingCenter.y + panel.height / 2)
        case .bottom:
            return CGPoint(x: restingCenter.x, y: restingCenter.y - panel.height / 2)
        case .left:
            return CGPoint(x: restingCenter.x + panel.width / 2, y: restingCenter.y)
        case .right:
            return CGPoint(x: restingCenter.x - panel.width / 2, y: restingCenter.y)
        }
    }

    private var displayedAssemblyCenter: CGPoint {
        let halfWidth = assemblySize.width / 2
        let halfHeight = assemblySize.height / 2
        let x = assemblyRestingCenter.x + dragTranslation.width
        let y = assemblyRestingCenter.y + dragTranslation.height

        return CGPoint(
            x: min(max(x, halfWidth + 4), max(halfWidth + 4, canvasSize.width - halfWidth - 4)),
            y: min(max(y, halfHeight + 4), max(halfHeight + 4, canvasSize.height - halfHeight - 4))
        )
    }

    private var displayedMainCenter: CGPoint {
        CGPoint(
            x: displayedAssemblyCenter.x + (restingCenter.x - assemblyRestingCenter.x),
            y: displayedAssemblyCenter.y + (restingCenter.y - assemblyRestingCenter.y)
        )
    }

    private var toolbarFill: Color {
        Color(uiColor: .secondarySystemGroupedBackground)
            .opacity(state.isToolbarDragging ? 1 : 0.92)
    }

    private var toolbarStroke: Color {
        state.isToolbarDragging
            ? Color.primary.opacity(0.18)
            : Color.primary.opacity(0.10)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            if !state.isWriting {
                toolbarAssembly
                    .position(displayedAssemblyCenter)
                    .simultaneousGesture(
                        dragGesture,
                        including: toolbarDraggable ? .all : .none
                    )
                    .opacity(1)
                    .transition(.opacity)

                if toolbarDraggable {
                    toolbarGrip
                        .position(displayedMainCenter)
                }
            }
        }
        .frame(width: canvasSize.width, height: canvasSize.height, alignment: .topLeading)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.14), value: state.isWriting)
        .animation(
            reduceMotion ? nil : .spring(response: 0.28, dampingFraction: 0.88),
            value: state.expandedTool
        )
        .allowsHitTesting(!state.isWriting)
    }

    private var toolbarAssembly: some View {
        Group {
            if panelInfo != nil {
                if resolvedEdge.isHorizontal {
                    if resolvedEdge == .top {
                        VStack(spacing: 0) {
                            mainCapsule
                            panel
                        }
                    } else {
                        VStack(spacing: 0) {
                            panel
                            mainCapsule
                        }
                    }
                } else {
                    if resolvedEdge == .left {
                        HStack(spacing: 0) {
                            mainCapsule
                            panel
                        }
                    } else {
                        HStack(spacing: 0) {
                            panel
                            mainCapsule
                        }
                    }
                }
            } else {
                mainCapsule
            }
        }
    }

    private var mainCapsule: some View {
        Group {
            if resolvedEdge.isHorizontal {
                HStack(spacing: WritingToolbarMetrics.segmentGap) {
                    ForEach(segments.indices, id: \.self) { index in
                        toolStrip(segments[index])
                    }
                }
            } else {
                VStack(spacing: WritingToolbarMetrics.segmentGap) {
                    ForEach(segments.indices, id: \.self) { index in
                        toolStrip(segments[index])
                    }
                }
            }
        }
        .frame(width: mainSize.width, height: mainSize.height)
        .animation(
            reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.86),
            value: state.toolbarEdge
        )
        .animation(
            reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.86),
            value: state.toolbarFraction
        )
    }

    private func toolStrip(_ tools: [WritingTool]) -> some View {
        Group {
            if resolvedEdge.isHorizontal {
                HStack(spacing: WritingToolbarMetrics.spacing) {
                    ForEach(tools) { tool in
                        toolButton(tool)
                    }
                }
            } else {
                VStack(spacing: WritingToolbarMetrics.spacing) {
                    ForEach(tools) { tool in
                        toolButton(tool)
                    }
                }
            }
        }
        .padding(WritingToolbarMetrics.padding)
        .frame(
            width: resolvedEdge.isHorizontal ? WritingToolbarMetrics.stripLength(for: tools.count) : WritingToolbarMetrics.barThickness,
            height: resolvedEdge.isHorizontal ? WritingToolbarMetrics.barThickness : WritingToolbarMetrics.stripLength(for: tools.count)
        )
        .background {
            Capsule()
                .fill(toolbarFill)
                .overlay {
                    Capsule()
                        .strokeBorder(toolbarStroke, lineWidth: 1)
                }
        }
    }

    private func toolButton(_ tool: WritingTool) -> some View {
        ToolButton(
            tool: tool,
            isSelected: state.activeTool == tool
                || (tool == .more && state.expandedTool == .more),
            accent: accent
        ) {
            handleToolTap(tool)
        }
    }

    @ViewBuilder
    private var panel: some View {
        if let tool = state.expandedTool,
           let size = panelSize(for: tool) {
            ToolPanelHost(
                state: state,
                onMoreTool: onMoreTool
            )
            .frame(width: size.width, height: size.height)
            .transition(
                .asymmetric(
                    insertion: .move(edge: panelEdge).combined(with: .opacity),
                    removal: .opacity
                )
            )
        }
    }

    private var panelEdge: Edge {
        switch resolvedEdge {
        case .top: return .top
        case .bottom: return .bottom
        case .left: return .leading
        case .right: return .trailing
        }
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 8, coordinateSpace: .named("writingSpace"))
            .updating($dragTranslation) { value, translation, _ in
                translation = value.translation
            }
            .onChanged { _ in
                if !state.isToolbarDragging {
                    state.isToolbarDragging = true
                    state.expandedTool = nil
                }
            }
            .onEnded { value in
                state.isToolbarDragging = false
                let target = CGPoint(
                    x: restingCenter.x + value.translation.width,
                    y: restingCenter.y + value.translation.height
                )

                if toolbarPosition == .free {
                    snapFreeToolbar(to: target)
                } else {
                    snapToolbar(to: target)
                }
            }
    }

    private var toolbarGrip: some View {
        Group {
            if resolvedEdge.isHorizontal {
                HStack(spacing: 2) {
                    ForEach(0..<3, id: \.self) { _ in
                        Circle()
                            .fill(Color.secondary.opacity(0.55))
                            .frame(width: 2.5, height: 2.5)
                    }
                }
                .padding(.horizontal, 5)
                .padding(.vertical, 3)
                .background(
                    Color(uiColor: .secondarySystemGroupedBackground),
                    in: Capsule()
                )
                .offset(y: -mainSize.height / 2 + 9)
            } else {
                VStack(spacing: 2) {
                    ForEach(0..<3, id: \.self) { _ in
                        Circle()
                            .fill(Color.secondary.opacity(0.55))
                            .frame(width: 2.5, height: 2.5)
                    }
                }
                .padding(.horizontal, 3)
                .padding(.vertical, 5)
                .background(
                    Color(uiColor: .secondarySystemGroupedBackground),
                    in: Capsule()
                )
                .offset(x: -mainSize.width / 2 + 9)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func handleToolTap(_ tool: WritingTool) {
        if tool == .assets {
            state.selectTool(.assets)
            onOpenAssets()
            return
        }

        state.selectTool(tool)
    }

    private func panelSize(for tool: WritingTool) -> CGSize? {
        var size = ToolPanelMetrics.size(for: tool, canvasSize: canvasSize)
        guard size != .zero else { return nil }

        if !resolvedEdge.isHorizontal {
            size.width = min(
                size.width,
                max(200, canvasSize.width - mainSize.width - 32)
            )
        }
        return size
    }

    private func snapToolbar(to center: CGPoint) {
        let topDistance = max(0, center.y - safeArea.top)
        let bottomDistance = max(0, canvasSize.height - safeArea.bottom - center.y)
        let leftDistance = max(0, center.x - safeArea.leading)
        let rightDistance = max(0, canvasSize.width - safeArea.trailing - center.x)

        let distances: [(WritingToolbarEdge, CGFloat)] = [
            (.top, topDistance),
            (.bottom, bottomDistance),
            (.left, leftDistance),
            (.right, rightDistance)
        ]

        let nearest = distances.min { $0.1 < $1.1 }?.0 ?? .bottom
        state.toolbarEdge = nearest

        if nearest.isHorizontal {
            state.toolbarFraction = min(
                max(center.x / max(canvasSize.width, 1), 0.12),
                0.88
            )
        } else {
            state.toolbarFraction = min(
                max(center.y / max(canvasSize.height, 1), 0.12),
                0.88
            )
        }

        LumenHaptics.impact(.light)
    }

    private func snapFreeToolbar(to center: CGPoint) {
        let halfWidth = mainSize.width / 2
        let halfHeight = mainSize.height / 2
        let x = min(max(center.x, halfWidth + 4), max(halfWidth + 4, canvasSize.width - halfWidth - 4))
        let y = min(max(center.y, halfHeight + 4), max(halfHeight + 4, canvasSize.height - halfHeight - 4))

        toolbarFreeX = Double(x / max(canvasSize.width, 1))
        toolbarFreeY = Double(y / max(canvasSize.height, 1))
        LumenHaptics.impact(.light)
    }
}

private struct ToolButton: View {
    let tool: WritingTool
    let isSelected: Bool
    let accent: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: tool.symbol)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(isSelected ? accent : Color.primary.opacity(0.78))
                .frame(width: WritingToolbarMetrics.buttonSize, height: WritingToolbarMetrics.buttonSize)
                .background {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(isSelected ? accent.opacity(0.14) : Color.clear)
                }
                .contentShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        }
        .buttonStyle(.plain)
        .help(tool.title)
        .accessibilityLabel(tool.title)
        .accessibilityValue(isSelected ? "已选中" : "")
    }
}
