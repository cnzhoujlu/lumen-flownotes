import Combine
import Foundation
import SwiftUI
import UIKit

@MainActor
final class DrawingState: ObservableObject {
    static let presetColors = [
        "#1C1C1E",
        "#3E7CB1",
        "#B45F45",
        "#557A63",
        "#9B6076"
    ]

    // Tool selection
    @Published var activeTool: WritingTool = .pen
    @Published var expandedTool: WritingTool?

    // Pen
    @Published var brush: BrushKind = .pen
    @Published var colorHex = "#1C1C1E"
    @Published var width: CGFloat = 6
    @Published var widthPreset = 1

    // Eraser
    @Published var eraserMode: EraserMode = .pixel
    @Published var eraserSize: CGFloat = 12
    @Published var eraserExcludedBrushes: Set<BrushKind> = [.pencil]

    // Lasso
    @Published var lassoMode: LassoMode = .freehand
    @Published var lassoFilter: LassoFilter = .all

    // Shapes
    @Published var shapeKind: ShapeKind = .rectangle
    @Published var arrowKind: ArrowKind = .straightSingle
    @Published var usesArrowForInsertion = false
    @Published var linePattern: LinePattern = .solid
    @Published var shapeFillEnabled = false
    @Published var shapeLineWidth: CGFloat = 2
    @Published var shapeCornerRadius: CGFloat = 0

    // Objects
    @Published var objects: [CanvasObject] = []
    @Published var selectedObjectID: CanvasObject.ID?
    @Published var editingTextObjectID: CanvasObject.ID?

    // Toolbar and page
    @Published var isWriting = false
    @Published var isToolbarDragging = false
    @Published var toolbarEdge: WritingToolbarEdge = .bottom
    @Published var toolbarFraction: CGFloat = 0.5
    @Published var currentPage = 52
    @Published var pageCount = 200
    @Published var paperStyle: PaperStyle = .plain
    @Published var isLaserActive = false

    var color: Color {
        Color(hex: colorHex)
    }

    var selectedObject: CanvasObject? {
        guard let selectedObjectID else { return nil }
        return objects.first { $0.id == selectedObjectID }
    }

    var isObjectEditing: Bool {
        activeTool.isObjectTool || selectedObjectID != nil
    }

    var isCanvasInteractive: Bool {
        activeTool.isCanvasTool
    }

    func selectTool(_ tool: WritingTool) {
        if tool == .more {
            expandedTool = expandedTool == .more ? nil : .more
            return
        }

        if tool == .assets {
            activeTool = .assets
            expandedTool = nil
            clearSelection()
            return
        }

        if activeTool == tool, tool.hasPanel {
            expandedTool = expandedTool == tool ? nil : tool
            return
        }

        activeTool = tool
        expandedTool = nil

        if !tool.isObjectTool {
            clearSelection()
        }
    }

    func showPanel(_ tool: WritingTool) {
        guard tool.hasPanel else { return }
        activeTool = tool
        expandedTool = tool
    }

    func togglePanel(_ tool: WritingTool) {
        guard tool.hasPanel else { return }
        withAnimation(.easeOut(duration: 0.12)) {
            expandedTool = expandedTool == tool ? nil : tool
        }
    }

    func setBrush(_ brush: BrushKind) {
        self.brush = brush
        activeTool = .pen
        expandedTool = .pen
    }

    func setColor(_ hex: String) {
        colorHex = hex
    }

    func setWidthPreset(_ index: Int, value: CGFloat) {
        widthPreset = index
        width = value
    }

    func setLinePattern(_ pattern: LinePattern) {
        linePattern = pattern
    }

    func selectShape(_ shape: ShapeKind) {
        shapeKind = shape
        usesArrowForInsertion = false
        activeTool = .shapes
        expandedTool = .shapes
    }

    func selectArrow(_ arrow: ArrowKind) {
        arrowKind = arrow
        usesArrowForInsertion = true
        activeTool = .shapes
        expandedTool = .shapes
    }

    func toggleEraserPreserve(_ brush: BrushKind) {
        if eraserExcludedBrushes.contains(brush) {
            eraserExcludedBrushes.remove(brush)
        } else {
            eraserExcludedBrushes.insert(brush)
        }
    }

    func clearSelection() {
        selectedObjectID = nil
        editingTextObjectID = nil
    }

    func updateObject(id: CanvasObject.ID, _ transform: (inout CanvasObject) -> Void) {
        guard let index = objects.firstIndex(where: { $0.id == id }) else { return }
        transform(&objects[index])
    }

    func updateSelectedObject(_ transform: (inout CanvasObject) -> Void) {
        guard let selectedObjectID else { return }
        updateObject(id: selectedObjectID, transform)
    }

    func deleteSelected() {
        guard let selectedObjectID else { return }
        objects.removeAll { $0.id == selectedObjectID }
        clearSelection()
    }

    func bringSelectedToFront() {
        guard let selectedObjectID,
              let index = objects.firstIndex(where: { $0.id == selectedObjectID })
        else { return }

        let object = objects.remove(at: index)
        objects.append(object)
    }

    func sendSelectedToBack() {
        guard let selectedObjectID,
              let index = objects.firstIndex(where: { $0.id == selectedObjectID })
        else { return }

        let object = objects.remove(at: index)
        objects.insert(object, at: 0)
    }

    func beginTextEditing(_ id: CanvasObject.ID) {
        editingTextObjectID = id
        selectedObjectID = id
    }

    func endTextEditing() {
        editingTextObjectID = nil
    }

    // MARK: - Create objects

    func addShape(at point: CGPoint) {
        let size: CGSize
        switch shapeKind {
        case .circle:
            size = CGSize(width: 126, height: 126)
        case .triangle, .diamond:
            size = CGSize(width: 150, height: 128)
        case .rectangle, .ellipse:
            size = CGSize(width: 180, height: 120)
        }
        addShape(in: CGRect(
            x: point.x - size.width / 2,
            y: point.y - size.height / 2,
            width: size.width,
            height: size.height
        ))
    }

    func addShape(in rect: CGRect) {
        var style = CanvasObjectStyle()
        style.strokeHex = colorHex
        style.fillHex = colorHex
        style.fillEnabled = shapeFillEnabled
        style.lineWidth = shapeLineWidth
        style.linePattern = linePattern
        style.cornerRadius = shapeCornerRadius

        let object = CanvasObject(
            kind: .shape(shapeKind),
            center: CGPoint(x: rect.midX, y: rect.midY),
            size: CGSize(width: max(44, rect.width), height: max(44, rect.height)),
            style: style
        )
        objects.append(object)
        selectedObjectID = object.id
    }

    func addArrow(at point: CGPoint) {
        addArrow(in: CGRect(
            x: point.x - 100,
            y: point.y - 40,
            width: 200,
            height: 80
        ))
    }

    func addArrow(in rect: CGRect) {
        var style = CanvasObjectStyle()
        style.strokeHex = colorHex
        style.lineWidth = shapeLineWidth
        style.linePattern = linePattern

        let object = CanvasObject(
            kind: .arrow(arrowKind),
            center: CGPoint(x: rect.midX, y: rect.midY),
            size: CGSize(width: max(44, rect.width), height: max(44, rect.height)),
            style: style
        )
        objects.append(object)
        selectedObjectID = object.id
    }

    func addText(at point: CGPoint) {
        var style = CanvasObjectStyle()
        style.textHex = colorHex
        style.fontSize = 22
        style.textBackgroundEnabled = false

        let object = CanvasObject(
            kind: .text,
            center: point,
            size: CGSize(width: 220, height: 70),
            style: style,
            text: "输入文字"
        )
        objects.append(object)
        selectedObjectID = object.id
        editingTextObjectID = object.id
    }

    func addImage(at point: CGPoint) {
        var style = CanvasObjectStyle()
        style.fillHex = "#D9E3EA"
        style.fillEnabled = true
        style.cornerRadius = 12

        let object = CanvasObject(
            kind: .image,
            center: point,
            size: CGSize(width: 210, height: 150),
            style: style,
            symbol: "photo"
        )
        objects.append(object)
        selectedObjectID = object.id
    }

    func addImage(_ image: UIImage, at point: CGPoint) {
        guard let data = image.jpegData(compressionQuality: 0.86) else { return }
        let maxSide: CGFloat = 360
        let ratio = min(maxSide / max(image.size.width, 1), maxSide / max(image.size.height, 1))
        let size = CGSize(
            width: max(60, image.size.width * ratio),
            height: max(60, image.size.height * ratio)
        )

        var style = CanvasObjectStyle()
        style.cornerRadius = 10

        let object = CanvasObject(
            kind: .image,
            center: point,
            size: size,
            style: style,
            symbol: "photo",
            imageData: data
        )
        objects.append(object)
        selectedObjectID = object.id
    }

    func setPaperStyle(_ style: PaperStyle) {
        paperStyle = style
    }

    func addAsset(_ asset: AssetItem, at point: CGPoint) {
        var style = CanvasObjectStyle()
        style.fillHex = "#EDF2F5"
        style.fillEnabled = true
        style.cornerRadius = 10

        let object = CanvasObject(
            kind: .image,
            center: point,
            size: CGSize(width: 100, height: 100),
            style: style,
            symbol: asset.symbol
        )
        objects.append(object)
        selectedObjectID = object.id
    }

    func addStickyNote(at point: CGPoint) {
        var style = CanvasObjectStyle()
        style.textHex = "#4A3B16"
        style.textBackgroundHex = "#FFF2B8"
        style.textBackgroundEnabled = true
        style.fontSize = 20
        style.cornerRadius = 12

        let object = CanvasObject(
            kind: .text,
            center: point,
            size: CGSize(width: 220, height: 130),
            style: style,
            text: "便签"
        )
        objects.append(object)
        selectedObjectID = object.id
        editingTextObjectID = object.id
    }

    func setPage(_ page: Int) {
        currentPage = min(max(1, page), max(1, pageCount))
    }
}
