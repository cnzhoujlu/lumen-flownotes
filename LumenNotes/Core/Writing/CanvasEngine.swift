import Foundation
import PencilKit
import SwiftUI
import UIKit

@MainActor
final class CanvasEngine {
    private weak var canvasView: PKCanvasView?
    private var pendingDrawing = PKDrawing()
    private var lastToolSignature = ""
    private(set) var isApplyingDrawing = false
    var onStrokeCommitted: (@MainActor () -> Void)?

    func attach(_ canvasView: PKCanvasView) {
        self.canvasView = canvasView
        lastToolSignature = ""
        isApplyingDrawing = true
        canvasView.drawing = pendingDrawing
        canvasView.undoManager?.removeAllActions()
        isApplyingDrawing = false
    }

    func detach() {
        canvasView = nil
    }

    func setDrawing(_ drawing: PKDrawing) {
        pendingDrawing = drawing
        guard let canvasView else { return }

        isApplyingDrawing = true
        canvasView.drawing = drawing
        // PencilKit keeps its own undo stack. The workspace owns undo/redo, so
        // a programmatic restore must not leave an older stroke waiting to be
        // replayed on the next user edit.
        canvasView.undoManager?.removeAllActions()
        isApplyingDrawing = false
    }

    var currentDrawing: PKDrawing {
        canvasView?.drawing ?? pendingDrawing
    }

    func resetViewport() {
        guard let canvasView else { return }
        canvasView.setZoomScale(1, animated: false)
        canvasView.contentOffset = .zero
    }

    func applyTool(_ state: DrawingState) {
        guard let canvasView else { return }

        let signature = [
            state.activeTool.rawValue,
            state.brush.rawValue,
            state.colorHex,
            String(format: "%.2f", state.width),
            state.eraserMode.rawValue,
            String(format: "%.2f", state.eraserSize),
            String(state.isLaserActive)
        ].joined(separator: "|")

        canvasView.isUserInteractionEnabled = state.activeTool.isCanvasTool
        canvasView.isRulerActive = state.activeTool == .ruler

        guard signature != lastToolSignature else { return }
        lastToolSignature = signature

        switch state.activeTool {
        case .eraser:
            let eraserType: PKEraserTool.EraserType = state.eraserMode == .pixel ? .bitmap : .vector
            canvasView.tool = PKEraserTool(eraserType, width: state.eraserSize)
        case .lasso:
            canvasView.tool = PKLassoTool()
        case .pen, .ruler:
            canvasView.tool = inkTool(for: state)
        case .shapes, .text, .image, .assets, .more:
            break
        }
    }

    private func inkTool(for state: DrawingState) -> PKInkingTool {
        let baseColor = UIColor(state.color)
        let width = max(1, state.width)

        switch state.brush {
        case .pen:
            return PKInkingTool(.pen, color: baseColor, width: width)
        case .pencil:
            return PKInkingTool(.pencil, color: baseColor, width: width)
        case .highlighter:
            return PKInkingTool(
                .marker,
                color: baseColor.withAlphaComponent(0.42),
                width: width * 1.8
            )
        case .marker:
            return PKInkingTool(.marker, color: baseColor, width: width * 1.35)
        case .watercolor:
            return PKInkingTool(
                .marker,
                color: baseColor.withAlphaComponent(0.68),
                width: width * 1.9
            )
        case .spray:
            return PKInkingTool(.pen, color: baseColor.withAlphaComponent(0.72), width: width * 1.45)
        case .brush:
            return PKInkingTool(.pen, color: baseColor, width: width * 1.85)
        case .shapeRecognition:
            return PKInkingTool(.pen, color: baseColor, width: width)
        }
    }
}
