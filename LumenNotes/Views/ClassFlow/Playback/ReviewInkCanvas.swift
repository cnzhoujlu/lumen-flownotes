import PencilKit
import SwiftUI
import UIKit

struct ReviewInkCanvas: UIViewRepresentable {
    @ObservedObject var store: ReviewInkStore
    let documentID: String
    let page: Int
    let pageSize: CGSize
    let scale: CGFloat
    let tool: ReviewInkTool
    let isWritable: Bool
    let onBegin: () -> Void

    @AppStorage(PreferenceKeys.reviewInkHex)
    private var reviewInkHex = PreferenceKeys.defaultReviewInkHex

    private var key: ReviewPageKey {
        ReviewPageKey(documentID: documentID, page: page)
    }

    func makeUIView(context: Context) -> PKCanvasView {
        let canvasView = PKCanvasView()
        canvasView.backgroundColor = .clear
        canvasView.isOpaque = false
        canvasView.drawingPolicy = .anyInput
        canvasView.isScrollEnabled = false
        canvasView.minimumZoomScale = 1
        canvasView.maximumZoomScale = 1
        canvasView.alwaysBounceVertical = false
        canvasView.alwaysBounceHorizontal = false
        canvasView.overrideUserInterfaceStyle = .light
        canvasView.delegate = context.coordinator
        canvasView.isUserInteractionEnabled = isWritable
        canvasView.tool = canvasTool
        canvasView.drawing = store.drawing(for: key)

        context.coordinator.key = key
        context.coordinator.pageSize = pageSize
        context.coordinator.scale = scale
        context.coordinator.lastTool = tool
        context.coordinator.lastInkHex = reviewInkHex
        context.coordinator.lastWritable = isWritable

        return canvasView
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func updateUIView(_ canvasView: PKCanvasView, context: Context) {
        context.coordinator.parent = self
        let incomingKey = key

        if context.coordinator.key != incomingKey {
            if let oldKey = context.coordinator.key {
                store.setDrawing(
                    canvasView.drawing,
                    for: oldKey,
                    pageSize: context.coordinator.pageSize,
                    scale: context.coordinator.scale
                )
            }

            context.coordinator.key = incomingKey
            context.coordinator.pageSize = pageSize
            context.coordinator.scale = scale
            canvasView.drawing = store.drawing(for: incomingKey)
        }

        if context.coordinator.lastWritable != isWritable {
            canvasView.isUserInteractionEnabled = isWritable
            context.coordinator.lastWritable = isWritable
        }

        if context.coordinator.lastTool != tool
            || context.coordinator.lastInkHex != reviewInkHex {
            canvasView.tool = canvasTool
            context.coordinator.lastTool = tool
            context.coordinator.lastInkHex = reviewInkHex
        }
    }

    static func dismantleUIView(_ uiView: PKCanvasView, coordinator: Coordinator) {
        uiView.delegate = nil
    }

    private var canvasTool: any PKTool {
        switch tool {
        case .pen:
            return PKInkingTool(
                .pencil,
                color: UIColor(Color(hex: reviewInkHex)),
                width: 4
            )
        case .eraser:
            return PKEraserTool(.vector)
        }
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: ReviewInkCanvas
        var key: ReviewPageKey?
        var pageSize: CGSize = .zero
        var scale: CGFloat = 2
        var lastTool: ReviewInkTool?
        var lastInkHex: String?
        var lastWritable: Bool?

        init(parent: ReviewInkCanvas) {
            self.parent = parent
        }

        func canvasViewDidBeginUsingTool(_ canvasView: PKCanvasView) {
            guard parent.isWritable else { return }
            parent.onBegin()
        }

        func canvasViewDidEndUsingTool(_ canvasView: PKCanvasView) {
            guard parent.isWritable,
                  let key = key
            else { return }

            parent.store.setDrawing(
                canvasView.drawing,
                for: key,
                pageSize: pageSize,
                scale: scale
            )
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            // Deliberately no-op. The review layer is snapshotted on stroke end.
        }
    }
}
