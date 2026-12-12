import SwiftUI

struct CanvasObjectLayer: View {
    @ObservedObject var state: DrawingState
    @ObservedObject var workspace: WritingWorkspace
    let canvasSize: CGSize
    let accent: Color
    @ObservedObject var viewport: CanvasViewport

    @State private var shapeStart: CGPoint?
    @State private var shapeDraft: CGRect?

    var body: some View {
        ZStack {
            if state.isObjectEditing {
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        SpatialTapGesture()
                            .onEnded { value in
                                handleTap(at: value.location)
                            }
                    )
                    .simultaneousGesture(shapeCreationGesture)
            }

            if let draft = shapeDraft {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .stroke(
                        accent.opacity(0.9),
                        style: StrokeStyle(lineWidth: 1.5, dash: [6, 4])
                    )
                    .background(accent.opacity(0.06))
                    .frame(width: draft.width, height: draft.height)
                    .position(x: draft.midX, y: draft.midY)
                    .allowsHitTesting(false)
            }

            ForEach(state.objects) { object in
                CanvasObjectView(
                    object: object,
                    isEditingText: state.editingTextObjectID == object.id,
                    zoomScale: viewport.scale,
                    onSelect: {
                        if let editing = state.editingTextObjectID, editing != object.id {
                            state.endTextEditing()
                            workspace.commitSnapshot()
                        }
                        state.selectedObjectID = object.id
                    },
                    onUpdate: { updated in
                        state.updateObject(id: object.id) { current in
                            current = updated
                        }
                    },
                    onCommit: {
                        workspace.commitSnapshot()
                        LumenHaptics.impact(.light)
                    },
                    onTextChange: { text in
                        state.updateObject(id: object.id) { current in
                            current.text = text
                        }
                    },
                    onEndTextEditing: {
                        state.endTextEditing()
                        workspace.commitSnapshot()
                    }
                )
                .position(object.center)
                .allowsHitTesting(state.isObjectEditing)
            }

            if let selected = state.selectedObject, state.isObjectEditing {
                SelectionHandles(
                    object: selected,
                    accent: accent,
                    state: state,
                    workspace: workspace,
                    zoomScale: viewport.scale
                )
            }
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
        .scaleEffect(viewport.scale, anchor: .topLeading)
        .offset(viewport.offset)
    }

    private var shapeCreationGesture: some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { value in
                guard state.activeTool == .shapes, !viewport.isTransformed else { return }

                if shapeStart == nil {
                    let hit = state.objects.reversed().contains {
                        $0.contains(value.startLocation)
                    }
                    guard !hit else { return }
                    shapeStart = value.startLocation
                }

                guard let start = shapeStart else { return }
                shapeDraft = CGRect(
                    x: min(start.x, value.location.x),
                    y: min(start.y, value.location.y),
                    width: abs(value.location.x - start.x),
                    height: abs(value.location.y - start.y)
                )
            }
            .onEnded { _ in
                defer {
                    shapeStart = nil
                    shapeDraft = nil
                }
                guard state.activeTool == .shapes,
                      !viewport.isTransformed,
                      let draft = shapeDraft,
                      draft.width > 12,
                      draft.height > 12
                else { return }

                if state.usesArrowForInsertion {
                    state.addArrow(in: draft)
                } else {
                    state.addShape(in: draft)
                }
                workspace.commitSnapshot()
                LumenHaptics.impact(.light)
            }
    }

    private func handleTap(at location: CGPoint) {
        let hit = state.objects.reversed().first(where: { $0.contains(location) })

        if let editing = state.editingTextObjectID, hit?.id != editing {
            state.endTextEditing()
            workspace.commitSnapshot()
        }

        if let hit {
            state.selectedObjectID = hit.id
            state.editingTextObjectID = nil
            return
        }

        state.clearSelection()

        guard state.activeTool.isObjectTool else { return }

        switch state.activeTool {
        case .shapes:
            if state.usesArrowForInsertion {
                state.addArrow(at: location)
            } else {
                state.addShape(at: location)
            }
        case .text:
            state.addText(at: location)
        case .image:
            state.addImage(at: location)
        case .assets:
            break
        default:
            break
        }

        workspace.commitSnapshot()
    }
}
