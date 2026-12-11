import SwiftUI

struct CanvasObjectLayer: View {
    @ObservedObject var state: DrawingState
    @ObservedObject var workspace: WritingWorkspace
    let canvasSize: CGSize
    let accent: Color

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
            }

            ForEach(state.objects) { object in
                CanvasObjectView(
                    object: object,
                    isEditingText: state.editingTextObjectID == object.id,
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
                    workspace: workspace
                )
            }
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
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
