import Foundation
import SwiftUI

// MARK: - Session lifecycle

enum SessionPhase: String, CaseIterable, Identifiable {
    case idle
    case active
    case paused
    case review

    var id: String { rawValue }

    var title: String {
        switch self {
        case .idle: "未开始"
        case .active: "正在记录"
        case .paused: "已暂停"
        case .review: "回顾中"
        }
    }
}

enum QuickMarkerMode: String, CaseIterable, Identifiable, Hashable {
    case pencilDoubleTap
    case canvasDoubleTap
    case toolbarPinned

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pencilDoubleTap: "双击笔侧面"
        case .canvasDoubleTap: "双击画布"
        case .toolbarPinned: "工具栏常驻"
        }
    }

    var detail: String {
        switch self {
        case .pencilDoubleTap: "Mock：预留 Apple Pencil 双击回调"
        case .canvasDoubleTap: "Mock：预留画布双击手势"
        case .toolbarPinned: "Mock：标记按钮常驻书写工具栏"
        }
    }
}

enum PlaybackControllerStyle: String, CaseIterable, Identifiable, Hashable {
    case bottom
    case side
    case top

    var id: String { rawValue }

    var title: String {
        switch self {
        case .bottom: "底部横条"
        case .side: "侧边极简条"
        case .top: "顶部合并条"
        }
    }
}

enum ManualMarkerKind: String, CaseIterable, Identifiable, Hashable {
    case focus
    case question
    case review

    var id: String { rawValue }

    var title: String {
        switch self {
        case .focus: "重点"
        case .question: "疑问"
        case .review: "待复习"
        }
    }

    var symbol: String {
        switch self {
        case .focus: "star.fill"
        case .question: "questionmark.bubble.fill"
        case .review: "flag.fill"
        }
    }

    var colorHex: String {
        switch self {
        case .focus: "#C58B2A"
        case .question: "#3E7CB1"
        case .review: "#B45F45"
        }
    }
}

enum ReviewInkTool: String, CaseIterable, Identifiable {
    case pen
    case eraser

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pen: "复习笔"
        case .eraser: "橡皮"
        }
    }

    var symbol: String {
        switch self {
        case .pen: "pencil.tip"
        case .eraser: "eraser"
        }
    }
}

// MARK: - Timeline

enum TimelineEventKind: String, CaseIterable, Identifiable, Hashable {
    case marker
    case reading
    case note
    case highlight
    case snapshot
    case whiteboard

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .marker: "star.fill"
        case .reading: "doc.text"
        case .note: "pencil.and.scribble"
        case .highlight: "highlighter"
        case .snapshot: "rectangle.on.rectangle"
        case .whiteboard: "square.on.circle"
        }
    }

    var title: String {
        switch self {
        case .marker: "课堂标记"
        case .reading: "阅读讲义"
        case .note: "新增笔记"
        case .highlight: "荧光笔"
        case .snapshot: "画布快照"
        case .whiteboard: "白板推演"
        }
    }
}

struct ReviewFocus: Hashable {
    var x: CGFloat
    var y: CGFloat
    var width: CGFloat
    var height: CGFloat

    func rect(in size: CGSize) -> CGRect {
        CGRect(
            x: x * size.width,
            y: y * size.height,
            width: width * size.width,
            height: height * size.height
        )
    }
}

struct TimelineEvent: Identifiable, Hashable {
    let id: String
    let timeText: String
    let progress: Double
    let page: Int
    let kind: TimelineEventKind
    let title: String
    let detail: String
    let symbol: String
    let colorHex: String
    let focus: ReviewFocus?
    let anchorIDs: [String]

    var color: Color { Color(hex: colorHex) }

    init(
        id: String,
        timeText: String,
        progress: Double,
        page: Int,
        kind: TimelineEventKind,
        title: String,
        detail: String,
        symbol: String? = nil,
        colorHex: String? = nil,
        focus: ReviewFocus? = nil,
        anchorIDs: [String] = []
    ) {
        self.id = id
        self.timeText = timeText
        self.progress = min(max(progress, 0), 1)
        self.page = page
        self.kind = kind
        self.title = title
        self.detail = detail
        self.symbol = symbol ?? kind.symbol
        self.colorHex = colorHex ?? "#3E7CB1"
        self.focus = focus
        self.anchorIDs = anchorIDs
    }
}

struct CanvasAnchor: Identifiable, Hashable {
    let id: String
    let eventID: String
    let page: Int
    let x: CGFloat
    let y: CGFloat
    let symbol: String
    let colorHex: String

    var color: Color { Color(hex: colorHex) }
}

// MARK: - Ink and page mock

struct ReviewInkStroke: Identifiable {
    let id: String
    let points: [CGPoint]
    let colorHex: String
    let width: CGFloat
    let opacity: Double
    let isHighlighter: Bool

    init(
        id: String,
        points: [CGPoint],
        colorHex: String,
        width: CGFloat,
        opacity: Double = 1,
        isHighlighter: Bool = false
    ) {
        self.id = id
        self.points = points
        self.colorHex = colorHex
        self.width = width
        self.opacity = opacity
        self.isHighlighter = isHighlighter
    }
}

struct ClassFlowPageContent: Identifiable {
    var id: Int { page }

    let page: Int
    let title: String
    let subtitle: String
    let bodyLines: [String]
    let classroomStrokes: [ReviewInkStroke]
    let highlightStrokes: [ReviewInkStroke]
    let reviewStrokes: [ReviewInkStroke]
}

// MARK: - End summary

struct ClassFlowEndSummary: Hashable {
    let title: String
    let timeRange: String
    let durationText: String
    let readingText: String
}

// MARK: - Session

struct ClassFlowSession: Identifiable, Hashable {
    let id: String
    let courseID: String
    let courseName: String
    let documentID: String
    let documentTitle: String
    let title: String
    let date: Date
    let durationMinutes: Int
    let symbol: String
    let colorHex: String
    let pageRange: ClosedRange<Int>
    let events: [TimelineEvent]
    let anchors: [CanvasAnchor]
    let endSummary: ClassFlowEndSummary

    var color: Color { Color(hex: colorHex) }

    var pageCount: Int { pageRange.count }

    var durationText: String {
        if durationMinutes >= 60 {
            let hours = durationMinutes / 60
            let minutes = durationMinutes % 60
            return minutes == 0 ? "\(hours) 小时" : "\(hours) 小时 \(minutes) 分"
        }
        return "\(durationMinutes) 分钟"
    }

    var snapshot: ClassFlowSnapshot {
        ClassFlowSnapshot(
            id: id,
            courseName: courseName,
            title: title,
            date: date,
            durationMinutes: durationMinutes,
            symbol: symbol,
            colorHex: colorHex
        )
    }

    var writingDocument: WritingDocument {
        WritingDocument(
            id: documentID,
            courseID: courseID,
            courseName: courseName,
            title: documentTitle,
            symbol: symbol,
            colorHex: colorHex,
            kind: .document,
            initialPage: pageRange.lowerBound,
            pageCount: max(pageRange.upperBound, pageRange.lowerBound)
        )
    }

    func event(withID id: String) -> TimelineEvent? {
        events.first { $0.id == id }
    }

    func event(at progress: Double) -> TimelineEvent? {
        let clamped = min(max(progress, 0), 1)
        return events.last { $0.progress <= clamped } ?? events.first
    }

    func event(forPage page: Int) -> TimelineEvent? {
        events.last { $0.page <= page } ?? events.first
    }

    func page(for progress: Double) -> Int {
        let clamped = min(max(progress, 0), 1)
        let offset = Int((Double(pageCount - 1) * clamped).rounded())
        return pageRange.lowerBound + offset
    }

    func progress(forPage page: Int) -> Double {
        guard pageCount > 1 else { return 0 }
        let offset = min(max(page - pageRange.lowerBound, 0), pageCount - 1)
        return Double(offset) / Double(pageCount - 1)
    }

    func timeText(for progress: Double) -> String {
        let clamped = min(max(progress, 0), 1)
        let totalSeconds = Int((Double(durationMinutes) * 60) * clamped)
        let startHour = 9
        let hour = startHour + totalSeconds / 3_600
        let minute = (totalSeconds % 3_600) / 60
        return String(format: "%02d:%02d", hour, minute)
    }

    func anchors(on page: Int) -> [CanvasAnchor] {
        anchors.filter { $0.page == page }
    }
}

// MARK: - Playback

struct PlaybackProgress: Equatable {
    var isActive = false
    var isPlaying = false
    var progress: Double = 0
    var speed: Double = 1
    var currentPage: Int = 45
    var sessionID: String?
    var duration: Double = 120
}

struct ReviewLayerVisibility: Equatable {
    var classroomInk = true
    var reviewInk = true
    var highlights = true
}

enum LayerPanelMode: Equatable {
    case writing
    case review
    case playback
}

// MARK: - Review page key

struct ReviewPageKey: Hashable {
    let documentID: String
    let page: Int
}

enum ReviewPaperMetrics {
    static let aspectRatio: CGFloat = 0.76
    static let referenceWidth: CGFloat = 760
}
