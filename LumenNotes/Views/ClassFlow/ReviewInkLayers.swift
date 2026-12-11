import SwiftUI
import UIKit

struct ReviewInkVectorLayer: View {
    let strokes: [ReviewInkStroke]
    let colorOverride: Color?

    init(strokes: [ReviewInkStroke], colorOverride: Color? = nil) {
        self.strokes = strokes
        self.colorOverride = colorOverride
    }

    var body: some View {
        Canvas { context, size in
            let scale = size.width / ReviewPaperMetrics.referenceWidth

            for stroke in strokes {
                guard let first = stroke.points.first else { continue }

                var path = Path()
                path.move(to: point(first, in: size))
                for value in stroke.points.dropFirst() {
                    path.addLine(to: point(value, in: size))
                }

                let baseColor = colorOverride ?? Color(hex: stroke.colorHex)
                let color = baseColor.opacity(stroke.opacity)
                context.stroke(
                    path,
                    with: .color(color),
                    style: StrokeStyle(
                        lineWidth: max(1, stroke.width * scale),
                        lineCap: .round,
                        lineJoin: .round
                    )
                )
            }
        }
        .allowsHitTesting(false)
    }

    private func point(_ value: CGPoint, in size: CGSize) -> CGPoint {
        CGPoint(x: value.x * size.width, y: value.y * size.height)
    }
}

struct ReviewInkPageLayers: View {
    @ObservedObject var store: ReviewInkStore
    let content: ClassFlowPageContent
    let visibility: ReviewLayerVisibility
    let showsSnapshot: Bool

    @AppStorage(PreferenceKeys.reviewInkHex)
    private var reviewInkHex = PreferenceKeys.defaultReviewInkHex

    private var key: ReviewPageKey {
        ReviewPageKey(documentID: documentID, page: content.page)
    }

    private let documentID: String

    init(
        store: ReviewInkStore,
        documentID: String,
        content: ClassFlowPageContent,
        visibility: ReviewLayerVisibility,
        showsSnapshot: Bool
    ) {
        _store = ObservedObject(wrappedValue: store)
        _reviewInkHex = AppStorage(
            wrappedValue: PreferenceKeys.defaultReviewInkHex,
            PreferenceKeys.reviewInkHex
        )
        self.documentID = documentID
        self.content = content
        self.visibility = visibility
        self.showsSnapshot = showsSnapshot
    }

    var body: some View {
        ZStack {
            if visibility.classroomInk {
                ReviewInkVectorLayer(strokes: content.classroomStrokes)
            }

            if visibility.highlights {
                ReviewInkVectorLayer(strokes: content.highlightStrokes)
            }

            if visibility.reviewInk {
                ReviewInkVectorLayer(
                    strokes: content.reviewStrokes,
                    colorOverride: Color(hex: reviewInkHex)
                )

                if showsSnapshot,
                   let image = store.snapshot(for: key) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .allowsHitTesting(false)
                }
            }
        }
    }
}

struct ReviewInkSnapshotOverlay: View {
    @ObservedObject var store: ReviewInkStore
    let documentID: String
    let page: Int
    let visible: Bool

    @AppStorage(PreferenceKeys.reviewInkHex)
    private var reviewInkHex = PreferenceKeys.defaultReviewInkHex

    private var key: ReviewPageKey {
        ReviewPageKey(documentID: documentID, page: page)
    }

    private var seeded: [ReviewInkStroke] {
        ClassFlowMockData.seededReviewStrokes(documentID: documentID, page: page)
    }

    var body: some View {
        GeometryReader { proxy in
            let size = fittedPageSize(in: proxy.size)

            ZStack {
                ReviewInkVectorLayer(
                    strokes: seeded,
                    colorOverride: Color(hex: reviewInkHex)
                )

                if let image = store.snapshot(for: key) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                }
            }
            .frame(width: size.width, height: size.height)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .opacity(visible ? 1 : 0)
        .allowsHitTesting(false)
    }
}

struct ReviewPaperPage: View {
    let session: ClassFlowSession
    let content: ClassFlowPageContent
    let selectedEvent: TimelineEvent?
    let visibility: ReviewLayerVisibility
    let store: ReviewInkStore
    let showsSnapshot: Bool
    let showsAnchors: Bool
    let onAnchorTap: ((CanvasAnchor) -> Void)?

    init(
        session: ClassFlowSession,
        content: ClassFlowPageContent,
        selectedEvent: TimelineEvent?,
        visibility: ReviewLayerVisibility,
        store: ReviewInkStore,
        showsSnapshot: Bool,
        showsAnchors: Bool,
        onAnchorTap: ((CanvasAnchor) -> Void)? = nil
    ) {
        self.session = session
        self.content = content
        self.selectedEvent = selectedEvent
        self.visibility = visibility
        self.store = store
        self.showsSnapshot = showsSnapshot
        self.showsAnchors = showsAnchors
        self.onAnchorTap = onAnchorTap
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let anchors = showsAnchors ? session.anchors(on: content.page) : []
            let focus = selectedEvent?.page == content.page
                ? selectedEvent?.focus
                : nil

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white)

                pageCopy
                    .padding(26)

                ReviewInkPageLayers(
                    store: store,
                    documentID: session.documentID,
                    content: content,
                    visibility: visibility,
                    showsSnapshot: showsSnapshot
                )

                if let focus {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(session.color.opacity(0.08))
                        .overlay {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .strokeBorder(session.color.opacity(0.8), lineWidth: 1.5)
                        }
                        .frame(
                            width: max(24, focus.width * size.width),
                            height: max(20, focus.height * size.height)
                        )
                        .position(
                            x: (focus.x + focus.width / 2) * size.width,
                            y: (focus.y + focus.height / 2) * size.height
                        )
                        .allowsHitTesting(false)
                }

                if showsAnchors {
                    ForEach(anchors) { anchor in
                        Button {
                            onAnchorTap?(anchor)
                        } label: {
                            Image(systemName: anchor.symbol)
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(anchor.color)
                                .frame(width: 44, height: 44)
                                .background(
                                    Circle()
                                        .fill(Color.white.opacity(0.94))
                                )
                                .overlay {
                                    Circle()
                                        .stroke(
                                            anchor.eventID == selectedEvent?.id
                                                ? anchor.color
                                                : anchor.color.opacity(0.28),
                                            lineWidth: anchor.eventID == selectedEvent?.id ? 2 : 1
                                        )
                                }
                        }
                        .buttonStyle(.plain)
                        .position(
                            x: min(max(anchor.x * size.width, 22), size.width - 22),
                            y: min(max(anchor.y * size.height, 22), size.height - 22)
                        )
                        .accessibilityLabel("\(anchor.symbol) 课堂锚点")
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
            }
        }
    }

    private var pageCopy: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(alignment: .firstTextBaseline) {
                Text(content.subtitle)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(session.color)
                    .lineLimit(1)

                Spacer(minLength: 8)

                Text("P \(content.page)")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.tertiary)
            }

            Text(content.title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)

            VStack(alignment: .leading, spacing: 9) {
                ForEach(content.bodyLines.indices, id: \.self) { index in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(session.color.opacity(index == 2 ? 0.8 : 0.24))
                            .frame(width: 4, height: 4)

                        Text(content.bodyLines[index])
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            .padding(.top, 3)

            Spacer(minLength: 0)

            Text("ClassFlow 课堂预览 · 只读")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

func fittedPageSize(in available: CGSize) -> CGSize {
    let ratio = ReviewPaperMetrics.aspectRatio
    let width = min(available.width, available.height * ratio)
    return CGSize(width: max(1, width), height: max(1, width / ratio))
}
