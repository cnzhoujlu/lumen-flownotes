import SwiftUI

struct PaperBackgroundView: View {
    let style: PaperStyle

    var body: some View {
        ZStack {
            style.background

            Canvas { context, size in
                switch style {
                case .plain, .cream:
                    break

                case .lined:
                    var path = Path()
                    var y: CGFloat = 42
                    while y < size.height {
                        path.move(to: CGPoint(x: 28, y: y))
                        path.addLine(to: CGPoint(x: size.width - 28, y: y))
                        y += 28
                    }
                    context.stroke(path, with: .color(style.ruleColor), lineWidth: 0.7)

                case .grid:
                    var path = Path()
                    var x: CGFloat = 28
                    while x < size.width {
                        path.move(to: CGPoint(x: x, y: 24))
                        path.addLine(to: CGPoint(x: x, y: size.height - 24))
                        x += 28
                    }
                    var y: CGFloat = 24
                    while y < size.height {
                        path.move(to: CGPoint(x: 28, y: y))
                        path.addLine(to: CGPoint(x: size.width - 28, y: y))
                        y += 28
                    }
                    context.stroke(path, with: .color(style.ruleColor), lineWidth: 0.6)

                case .dots:
                    for x in stride(from: CGFloat(28), to: size.width, by: 28) {
                        for y in stride(from: CGFloat(28), to: size.height, by: 28) {
                            let dot = CGRect(x: x - 1, y: y - 1, width: 2, height: 2)
                            context.fill(Path(ellipseIn: dot), with: .color(style.ruleColor))
                        }
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }
}
