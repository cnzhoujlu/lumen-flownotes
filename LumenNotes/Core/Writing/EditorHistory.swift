import PencilKit

struct EditorSnapshot {
    var drawing: PKDrawing
    var objects: [CanvasObject]
}

final class EditorHistory {
    private var undoStack: [EditorSnapshot]
    private var redoStack: [EditorSnapshot] = []
    private let limit: Int

    init(initial: EditorSnapshot, limit: Int = 50) {
        self.undoStack = [initial]
        self.limit = limit
    }

    var canUndo: Bool {
        undoStack.count > 1
    }

    var canRedo: Bool {
        !redoStack.isEmpty
    }

    func record(_ snapshot: EditorSnapshot) {
        undoStack.append(snapshot)
        if undoStack.count > limit + 1 {
            undoStack.removeFirst(undoStack.count - limit - 1)
        }
        redoStack.removeAll()
    }

    func undo(current: EditorSnapshot) -> EditorSnapshot? {
        guard canUndo else { return nil }
        redoStack.append(current)
        undoStack.removeLast()
        return undoStack.last
    }

    func redo(current: EditorSnapshot) -> EditorSnapshot? {
        guard let next = redoStack.popLast() else { return nil }
        undoStack.append(next)
        return next
    }
}
