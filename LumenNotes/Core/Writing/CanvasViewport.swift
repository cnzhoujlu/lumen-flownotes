import Combine
import CoreGraphics
import Foundation

@MainActor
final class CanvasViewport: ObservableObject {
    @Published private(set) var scale: CGFloat = 1
    @Published private(set) var offset: CGSize = .zero

    var isTransformed: Bool {
        abs(scale - 1) > 0.005 || abs(offset.width) > 0.5 || abs(offset.height) > 0.5
    }

    func update(scale: CGFloat, contentOffset: CGPoint) {
        let clampedScale = min(max(scale, 0.5), 4)
        let nextScale = abs(clampedScale - self.scale) > 0.001
            ? clampedScale
            : self.scale
        let nextOffset = CGSize(
            width: -contentOffset.x,
            height: -contentOffset.y
        )

        guard nextScale != self.scale || nextOffset != offset else { return }
        self.scale = nextScale
        self.offset = nextOffset
    }

    func reset() {
        guard scale != 1 || offset != .zero else { return }
        scale = 1
        offset = .zero
    }
}
