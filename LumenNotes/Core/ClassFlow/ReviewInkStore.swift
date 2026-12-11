import Combine
import PencilKit
import UIKit

@MainActor
final class ReviewInkStore: ObservableObject {
    @Published private(set) var snapshots: [ReviewPageKey: UIImage] = [:]

    private var drawings: [ReviewPageKey: PKDrawing] = [:]

    func drawing(for key: ReviewPageKey) -> PKDrawing {
        drawings[key] ?? PKDrawing()
    }

    func snapshot(for key: ReviewPageKey) -> UIImage? {
        snapshots[key]
    }

    func hasInk(for key: ReviewPageKey) -> Bool {
        !drawing(for: key).strokes.isEmpty
    }

    func hasLiveInk(documentID: String) -> Bool {
        drawings.contains {
            $0.key.documentID == documentID && !$0.value.strokes.isEmpty
        }
    }

    func setDrawing(
        _ drawing: PKDrawing,
        for key: ReviewPageKey,
        pageSize: CGSize,
        scale: CGFloat
    ) {
        drawings[key] = drawing
        refreshSnapshot(for: key, pageSize: pageSize, scale: scale)
    }

    func refreshSnapshot(for key: ReviewPageKey, pageSize: CGSize, scale: CGFloat) {
        let drawing = drawing(for: key)
        guard !drawing.strokes.isEmpty,
              pageSize.width > 1,
              pageSize.height > 1
        else {
            if snapshots[key] != nil {
                snapshots[key] = nil
            }
            return
        }

        let bounds = CGRect(origin: .zero, size: pageSize)
        let image = drawing.image(from: bounds, scale: max(1, scale))
        snapshots[key] = image
    }

    func clear(documentID: String) {
        drawings = drawings.filter { $0.key.documentID != documentID }
        snapshots = snapshots.filter { $0.key.documentID != documentID }
    }
}
