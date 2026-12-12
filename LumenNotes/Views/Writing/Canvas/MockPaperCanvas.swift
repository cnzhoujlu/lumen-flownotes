import PencilKit
import SwiftUI
import UIKit

struct MockPaperCanvas: UIViewRepresentable {
    @ObservedObject var state: DrawingState
    let engine: CanvasEngine
    let viewport: CanvasViewport
    let palmRejectionEnabled: Bool
    let onDoubleTap: () -> Void
    let onPencilDoubleTap: () -> Void
    let onEdgeSwipe: () -> Void

    func makeUIView(context: Context) -> PKCanvasView {
        let canvasView = PKCanvasView()
        canvasView.backgroundColor = .clear
        canvasView.isOpaque = false
        canvasView.alwaysBounceVertical = false
        canvasView.alwaysBounceHorizontal = false
        canvasView.delegate = context.coordinator
        canvasView.overrideUserInterfaceStyle = .light
        canvasView.minimumZoomScale = 0.5
        canvasView.maximumZoomScale = 4
        canvasView.bouncesZoom = true
        canvasView.panGestureRecognizer.minimumNumberOfTouches = 2

        applyDrawingPreferences(to: canvasView)

        let doubleTap = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleCanvasDoubleTap)
        )
        doubleTap.numberOfTapsRequired = 2
        doubleTap.cancelsTouchesInView = false
        canvasView.addGestureRecognizer(doubleTap)

        let leftEdge = UIScreenEdgePanGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleEdgeSwipe(_:))
        )
        leftEdge.edges = .left
        leftEdge.cancelsTouchesInView = false
        canvasView.addGestureRecognizer(leftEdge)

        let rightEdge = UIScreenEdgePanGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleEdgeSwipe(_:))
        )
        rightEdge.edges = .right
        rightEdge.cancelsTouchesInView = false
        canvasView.addGestureRecognizer(rightEdge)

        let pencilInteraction = UIPencilInteraction()
        pencilInteraction.delegate = context.coordinator
        canvasView.addInteraction(pencilInteraction)

        engine.attach(canvasView)
        engine.applyTool(state)
        viewport.update(scale: canvasView.zoomScale, contentOffset: canvasView.contentOffset)
        return canvasView
    }

    func updateUIView(_ canvasView: PKCanvasView, context: Context) {
        context.coordinator.parent = self
        applyDrawingPreferences(to: canvasView)
        engine.applyTool(state)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    static func dismantleUIView(_ uiView: PKCanvasView, coordinator: Coordinator) {
        uiView.delegate = nil
    }

    private func applyDrawingPreferences(to canvasView: PKCanvasView) {
        canvasView.drawingPolicy = palmRejectionEnabled ? .pencilOnly : .anyInput
        canvasView.isScrollEnabled = true
        canvasView.minimumZoomScale = 0.5
        canvasView.maximumZoomScale = 4
        canvasView.bouncesZoom = true
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate, UIPencilInteractionDelegate {
        var parent: MockPaperCanvas

        init(parent: MockPaperCanvas) {
            self.parent = parent
        }

        func canvasViewDidBeginUsingTool(_ canvasView: PKCanvasView) {
            guard !parent.engine.isApplyingDrawing else { return }
            parent.state.isWriting = true
            parent.state.expandedTool = nil
            parent.state.clearSelection()
        }

        func canvasViewDidEndUsingTool(_ canvasView: PKCanvasView) {
            guard !parent.engine.isApplyingDrawing else { return }
            parent.state.isWriting = false
            parent.engine.onStrokeCommitted?()
        }

        func scrollViewDidZoom(_ scrollView: UIScrollView) {
            parent.viewport.update(
                scale: scrollView.zoomScale,
                contentOffset: scrollView.contentOffset
            )
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            parent.viewport.update(
                scale: scrollView.zoomScale,
                contentOffset: scrollView.contentOffset
            )
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            // Deliberately no-op. PKDrawing is not mirrored into SwiftUI state
            // while a stroke is in flight; the workspace snapshots on stroke end.
        }

        @objc func handleCanvasDoubleTap(_ recognizer: UITapGestureRecognizer) {
            parent.onDoubleTap()
        }

        @objc func handleEdgeSwipe(_ recognizer: UIScreenEdgePanGestureRecognizer) {
            guard recognizer.state == .ended else { return }
            parent.onEdgeSwipe()
        }

        func pencilInteractionDidTap(_ interaction: UIPencilInteraction) {
            parent.onPencilDoubleTap()
        }
    }
}
