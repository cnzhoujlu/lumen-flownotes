import Foundation
import SwiftUI
import UIKit

struct CanvasObjectView: View {
    let object: CanvasObject
    let isEditingText: Bool
    let zoomScale: CGFloat
    let onSelect: () -> Void
    let onUpdate: (CanvasObject) -> Void
    let onCommit: () -> Void
    let onTextChange: (String) -> Void
    let onEndTextEditing: () -> Void

    @State private var moveStart: CGPoint?
    @State private var rotationStart: Double?
    @State private var dragOffset: CGSize = .zero
    @GestureState private var liveMagnification: CGFloat = 1

    var body: some View {
        objectContent
            .frame(width: object.size.width, height: object.size.height)
            .opacity(object.style.opacity)
            .rotationEffect(.degrees(object.rotation))
            .scaleEffect(liveMagnification)
            .offset(dragOffset)
            .contentShape(Rectangle())
            .onTapGesture(perform: onSelect)
            .gesture(moveGesture)
            .simultaneousGesture(rotationGesture)
            .simultaneousGesture(magnificationGesture)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityName)
    }

    @ViewBuilder
    private var objectContent: some View {
        switch object.kind {
        case .shape, .arrow:
            ShapeCanvasObjectView(object: object)
        case .text:
            TextCanvasObjectView(
                object: object,
                isEditing: isEditingText,
                onTextChange: onTextChange,
                onCommit: onCommit,
                onEndEditing: onEndTextEditing
            )
        case .image:
            ImageCanvasObjectView(object: object)
        }
    }

    private var moveGesture: some Gesture {
        DragGesture(minimumDistance: 2, coordinateSpace: .named("writingSpace"))
            .onChanged { value in
                if moveStart == nil {
                    moveStart = object.center
                    onSelect()
                }
                let zoom = max(0.5, zoomScale)
                dragOffset = CGSize(
                    width: value.translation.width / zoom,
                    height: value.translation.height / zoom
                )
            }
            .onEnded { value in
                guard let start = moveStart else { return }

                let zoom = max(0.5, zoomScale)
                var updated = object
                updated.center = CGPoint(
                    x: start.x + value.translation.width / zoom,
                    y: start.y + value.translation.height / zoom
                )
                onUpdate(updated)
                moveStart = nil
                dragOffset = .zero
                onCommit()
            }
    }

    private var magnificationGesture: some Gesture {
        MagnificationGesture()
            .updating($liveMagnification) { value, state, _ in
                state = value
            }
            .onEnded { value in
                var updated = object
                updated.size = CGSize(
                    width: max(44, object.size.width * value),
                    height: max(44, object.size.height * value)
                )
                onUpdate(updated)
                onCommit()
            }
    }

    private var rotationGesture: some Gesture {
        RotationGesture()
            .onChanged { angle in
                if rotationStart == nil {
                    rotationStart = object.rotation
                }
                guard let start = rotationStart else { return }

                var updated = object
                updated.rotation = start + angle.degrees
                onUpdate(updated)
            }
            .onEnded { _ in
                rotationStart = nil
                onCommit()
            }
    }

    private var accessibilityName: String {
        switch object.kind {
        case .shape(let shape):
            return shape.title
        case .arrow(let arrow):
            return arrow.title
        case .text:
            return object.text.isEmpty ? "文本框" : object.text
        case .image:
            return "图片"
        }
    }
}

private struct ShapeCanvasObjectView: View {
    let object: CanvasObject

    private var kind: CanvasObjectKind { object.kind }

    var body: some View {
        let shape = CanvasObjectShape(
            kind: kind,
            cornerRadius: object.style.cornerRadius
        )

        ZStack {
            if object.style.fillEnabled {
                shape.fill(object.style.fillColor)
            }

            shape.stroke(
                object.style.strokeColor,
                style: StrokeStyle(
                    lineWidth: object.style.lineWidth,
                    lineCap: .round,
                    lineJoin: .round,
                    dash: object.style.linePattern == .dashed ? [8, 5] : []
                )
            )
        }
    }
}

private struct TextCanvasObjectView: View {
    let object: CanvasObject
    let isEditing: Bool
    let onTextChange: (String) -> Void
    let onCommit: () -> Void
    let onEndEditing: () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        ZStack(alignment: object.style.alignment.frameAlignment) {
            if object.style.textBackgroundEnabled {
                RoundedRectangle(
                    cornerRadius: max(6, object.style.cornerRadius),
                    style: .continuous
                )
                .fill(object.style.textBackgroundColor)
            }

            if isEditing {
                TextField(
                    "",
                    text: Binding(
                        get: { object.text },
                        set: onTextChange
                    ),
                    axis: .vertical
                )
                .focused($isFocused)
                .textFieldStyle(.plain)
                .font(
                    .system(
                        size: object.style.fontSize,
                        weight: object.style.isBold ? .bold : .regular,
                        design: object.style.fontDesign.design
                    )
                )
                .foregroundStyle(object.style.textColor)
                .multilineTextAlignment(object.style.alignment.textAlignment)
                .lineLimit(8)
                .padding(6)
                .onAppear {
                    isFocused = true
                }
                .onSubmit {
                    onCommit()
                    onEndEditing()
                }
                .onChange(of: isFocused) { _, focused in
                    if !focused {
                        onCommit()
                        onEndEditing()
                    }
                }
            } else {
                Text(object.text.isEmpty ? "输入文字" : object.text)
                    .font(
                        .system(
                            size: object.style.fontSize,
                            weight: object.style.isBold ? .bold : .regular,
                            design: object.style.fontDesign.design
                        )
                    )
                    .italic(object.style.isItalic)
                    .underline(object.style.isUnderlined)
                    .foregroundStyle(object.style.textColor)
                    .multilineTextAlignment(object.style.alignment.textAlignment)
                    .padding(6)
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity,
                        alignment: object.style.alignment.frameAlignment
                    )
            }
        }
        .clipShape(
            RoundedRectangle(
                cornerRadius: max(6, object.style.cornerRadius),
                style: .continuous
            )
        )
    }
}

private struct ImageCanvasObjectView: View {
    let object: CanvasObject

    var body: some View {
        ZStack {
            RoundedRectangle(
                cornerRadius: max(4, object.style.cornerRadius),
                style: .continuous
            )
            .fill(object.style.fillColor)

            if let data = object.imageData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: object.symbol.isEmpty ? "photo" : object.symbol)
                    .font(.system(size: min(object.size.width, object.size.height) * 0.34, weight: .regular))
                    .foregroundStyle(Color.primary.opacity(0.58))
            }
        }
        .clipShape(
            RoundedRectangle(
                cornerRadius: max(4, object.style.cornerRadius),
                style: .continuous
            )
        )
    }
}

struct CanvasObjectShape: Shape {
    let kind: CanvasObjectKind
    let cornerRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        switch kind {
        case .shape(.rectangle):
            return Path(roundedRect: rect, cornerRadius: cornerRadius)
        case .shape(.circle):
            return Path(ellipseIn: rect)
        case .shape(.ellipse):
            return Path(ellipseIn: rect.insetBy(dx: 8, dy: 20))
        case .shape(.triangle):
            var path = Path()
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
            return path
        case .shape(.diamond):
            var path = Path()
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
            path.closeSubpath()
            return path
        case .arrow(let style):
            return arrowPath(in: rect, style: style)
        case .text, .image:
            return Path(roundedRect: rect, cornerRadius: cornerRadius)
        }
    }

    private func arrowPath(in rect: CGRect, style: ArrowKind) -> Path {
        var path = Path()

        let start = CGPoint(x: rect.minX + 12, y: rect.midY)
        let end = CGPoint(x: rect.maxX - 12, y: rect.midY)

        if style == .curvedSingle {
            path.move(to: start)
            path.addQuadCurve(
                to: end,
                control: CGPoint(x: rect.midX, y: rect.minY + 8)
            )
        } else {
            path.move(to: start)
            path.addLine(to: end)
        }

        let headLength: CGFloat = 12
        let headAngle: Double = 0.55
        let cosine = CGFloat(cos(headAngle))
        let sine = CGFloat(sin(headAngle))

        path.move(to: end)
        path.addLine(to: CGPoint(
            x: end.x - headLength * cosine,
            y: end.y - headLength * sine
        ))
        path.move(to: end)
        path.addLine(to: CGPoint(
            x: end.x - headLength * cosine,
            y: end.y + headLength * sine
        ))

        if style == .straightDouble {
            path.move(to: start)
            path.addLine(to: CGPoint(
                x: start.x + headLength * cosine,
                y: start.y - headLength * sine
            ))
            path.move(to: start)
            path.addLine(to: CGPoint(
                x: start.x + headLength * cosine,
                y: start.y + headLength * sine
            ))
        }

        return path
    }
}

struct SelectionHandles: View {
    let object: CanvasObject
    let accent: Color
    let state: DrawingState
    let workspace: WritingWorkspace
    let zoomScale: CGFloat

    @State private var activeHandle: Int?
    @State private var startObject: CanvasObject?

    private struct HandleSpec: Identifiable {
        let id: Int
        let point: CGPoint
        let direction: CGSize
    }

    private var handles: [HandleSpec] {
        let frame = object.frame
        return [
            HandleSpec(id: 0, point: CGPoint(x: frame.minX, y: frame.minY), direction: CGSize(width: -1, height: -1)),
            HandleSpec(id: 1, point: CGPoint(x: frame.midX, y: frame.minY), direction: CGSize(width: 0, height: -1)),
            HandleSpec(id: 2, point: CGPoint(x: frame.maxX, y: frame.minY), direction: CGSize(width: 1, height: -1)),
            HandleSpec(id: 3, point: CGPoint(x: frame.maxX, y: frame.midY), direction: CGSize(width: 1, height: 0)),
            HandleSpec(id: 4, point: CGPoint(x: frame.maxX, y: frame.maxY), direction: CGSize(width: 1, height: 1)),
            HandleSpec(id: 5, point: CGPoint(x: frame.midX, y: frame.maxY), direction: CGSize(width: 0, height: 1)),
            HandleSpec(id: 6, point: CGPoint(x: frame.minX, y: frame.maxY), direction: CGSize(width: -1, height: 1)),
            HandleSpec(id: 7, point: CGPoint(x: frame.minX, y: frame.midY), direction: CGSize(width: -1, height: 0))
        ]
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .stroke(accent.opacity(0.9), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                .frame(width: object.size.width, height: object.size.height)
                .position(object.center)

            ForEach(handles) { handle in
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .overlay {
                            Circle()
                                .strokeBorder(accent, lineWidth: 1.5)
                        }
                        .frame(width: 13, height: 13)

                    Color.clear
                        .frame(width: 30, height: 30)
                        .contentShape(Rectangle())
                }
                .frame(width: 30, height: 30)
                .position(handle.point)
                .highPriorityGesture(resizeGesture(for: handle))
            }
        }
        .allowsHitTesting(true)
    }

    private func resizeGesture(for handle: HandleSpec) -> some Gesture {
        DragGesture(minimumDistance: 1, coordinateSpace: .named("writingSpace"))
            .onChanged { value in
                if activeHandle != handle.id {
                    activeHandle = handle.id
                    startObject = object
                }
                guard let start = startObject else { return }

                let zoom = max(0.5, zoomScale)
                let dx = value.translation.width / zoom
                let dy = value.translation.height / zoom
                var minX = start.frame.minX
                var maxX = start.frame.maxX
                var minY = start.frame.minY
                var maxY = start.frame.maxY

                if handle.direction.width < 0 {
                    minX += dx
                    if maxX - minX < 44 { minX = maxX - 44 }
                } else if handle.direction.width > 0 {
                    maxX += dx
                    if maxX - minX < 44 { maxX = minX + 44 }
                }

                if handle.direction.height < 0 {
                    minY += dy
                    if maxY - minY < 44 { minY = maxY - 44 }
                } else if handle.direction.height > 0 {
                    maxY += dy
                    if maxY - minY < 44 { maxY = minY + 44 }
                }

                var updated = start
                updated.size = CGSize(width: maxX - minX, height: maxY - minY)
                updated.center = CGPoint(x: (minX + maxX) / 2, y: (minY + maxY) / 2)
                state.updateObject(id: object.id) { $0 = updated }
            }
            .onEnded { _ in
                activeHandle = nil
                startObject = nil
                workspace.commitSnapshot()
                LumenHaptics.impact(.light)
            }
    }
}
