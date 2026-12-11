import CoreGraphics
import Foundation

enum ClassFlowMockData {
    static let defaultEndSummary = ClassFlowEndSummary(
        title: "无机化学 B · 课堂已保存",
        timeRange: "09:00-10:35",
        durationText: "1 小时 35 分",
        readingText: "PDF 16 页，新增 2 页笔记"
    )

    // MARK: - Active chemistry session

    static var activeChemistrySession: ClassFlowSession {
        let events = chemistryEvents
        let anchors = chemistryAnchors

        return ClassFlowSession(
            id: "active-chemistry",
            courseID: "course-chemistry",
            courseName: "无机化学 B",
            documentID: "chem-slides",
            documentTitle: "无机化学 B 课件 P45–P60",
            title: "分子轨道 · 课堂现场",
            date: date(hour: 9, minute: 0),
            durationMinutes: 95,
            symbol: "atom",
            colorHex: "#3E7CB1",
            pageRange: 45...60,
            events: events,
            anchors: anchors,
            endSummary: defaultEndSummary
        )
    }

    static func activeSession(for course: Course, documentID: String) -> ClassFlowSession {
        if course.name == "无机化学 B" {
            return activeChemistrySession
        }

        let pageCount = max(1, min(16, course.fileCount + 6))
        let range = 1...pageCount
        return ClassFlowSession(
            id: "active-\(course.id)",
            courseID: course.id,
            courseName: course.name,
            documentID: documentID,
            documentTitle: "\(course.name) · 课堂讲义",
            title: "\(course.name) · 课堂现场",
            date: date(hour: 9, minute: 0),
            durationMinutes: 95,
            symbol: course.symbol,
            colorHex: course.colorHex,
            pageRange: range,
            events: genericEvents(range: range),
            anchors: genericAnchors(range: range),
            endSummary: ClassFlowEndSummary(
                title: "\(course.name) · 课堂已保存",
                timeRange: "09:00-10:35",
                durationText: "1 小时 35 分",
                readingText: "PDF \(pageCount) 页，新增 2 页笔记"
            )
        )
    }

    // MARK: - Archive

    static var archivedSessions: [ClassFlowSession] {
        [
            archiveSession(
                id: "flow-ligand",
                courseID: "course-chemistry",
                courseName: "无机化学 B",
                title: "配位化学 · 课堂推演",
                documentTitle: "配位化学手写推导",
                documentID: "chem-ligand",
                daysAgo: 2,
                duration: 46,
                symbol: "atom",
                colorHex: "#3E7CB1",
                range: 36...51
            ),
            archiveSession(
                id: "flow-rotation",
                courseID: "course-physics",
                courseName: "大学物理",
                title: "刚体转动 · 角动量守恒",
                documentTitle: "刚体转动 · 课堂讲义",
                documentID: "phys-rotation",
                daysAgo: 4,
                duration: 52,
                symbol: "gyroscope",
                colorHex: "#557A63",
                range: 12...27
            ),
            archiveSession(
                id: "flow-taylor",
                courseID: "course-math",
                courseName: "高等数学 A",
                title: "泰勒展开 · 例题精讲",
                documentTitle: "泰勒展开 · 课堂讲义",
                documentID: "math-taylor",
                daysAgo: 6,
                duration: 38,
                symbol: "function",
                colorHex: "#B06A3B",
                range: 8...23
            ),
            archiveSession(
                id: "flow-writing",
                courseID: "course-english",
                courseName: "学术英语",
                title: "Academic Writing · 论证结构",
                documentTitle: "Academic Writing · 论证结构",
                documentID: "english-argument",
                daysAgo: 8,
                duration: 44,
                symbol: "text.book.closed",
                colorHex: "#9B6076",
                range: 3...18
            )
        ]
    }

    static func completedSession(
        from session: ClassFlowSession,
        markers: [TimelineEvent]
    ) -> ClassFlowSession {
        let merged = (session.events + markers).sorted { $0.progress < $1.progress }
        return ClassFlowSession(
            id: "completed-\(UUID().uuidString)",
            courseID: session.courseID,
            courseName: session.courseName,
            documentID: session.documentID,
            documentTitle: session.documentTitle,
            title: session.title,
            date: date(hour: 9, minute: 0),
            durationMinutes: session.durationMinutes,
            symbol: session.symbol,
            colorHex: session.colorHex,
            pageRange: session.pageRange,
            events: merged,
            anchors: session.anchors,
            endSummary: session.endSummary
        )
    }

    // MARK: - Page content

    static func pageContent(for session: ClassFlowSession, page: Int) -> ClassFlowPageContent {
        let review = seededReviewStrokes(documentID: session.documentID, page: page)
        let isChemistry = session.documentID == "chem-slides"
        let focusPage = session.events.first(where: { $0.page == page })?.page ?? session.pageRange.lowerBound

        let classroom: [ReviewInkStroke]
        let highlights: [ReviewInkStroke]

        if isChemistry && page == 52 {
            classroom = chemistryClassroomStrokes
            highlights = chemistryHighlights
        } else if isChemistry && page == 48 {
            classroom = chemistryClassroomStrokes
            highlights = chemistryHighlights
        } else {
            classroom = genericClassroomStrokes(page: page)
            highlights = genericHighlights(page: page)
        }

        return ClassFlowPageContent(
            page: page,
            title: "第 \(page) 页 · \(session.documentTitle)",
            subtitle: "\(session.courseName) · \(session.title) · FOCUS P\(focusPage)",
            bodyLines: bodyLines(for: session, page: page),
            classroomStrokes: classroom,
            highlightStrokes: highlights,
            reviewStrokes: review
        )
    }

    static func seededReviewStrokes(documentID: String, page: Int) -> [ReviewInkStroke] {
        guard documentID == "chem-slides" else { return [] }

        switch page {
        case 52:
            return [
                stroke(
                    id: "review-52-a",
                    points: [
                        CGPoint(x: 0.66, y: 0.34),
                        CGPoint(x: 0.72, y: 0.37),
                        CGPoint(x: 0.78, y: 0.42),
                        CGPoint(x: 0.81, y: 0.49)
                    ],
                    color: "#203A72",
                    width: 3.2
                ),
                stroke(
                    id: "review-52-b",
                    points: [
                        CGPoint(x: 0.64, y: 0.56),
                        CGPoint(x: 0.70, y: 0.57),
                        CGPoint(x: 0.76, y: 0.55)
                    ],
                    color: "#203A72",
                    width: 2.6,
                    opacity: 0.88
                ),
                stroke(
                    id: "review-52-c",
                    points: [
                        CGPoint(x: 0.71, y: 0.62),
                        CGPoint(x: 0.74, y: 0.68),
                        CGPoint(x: 0.72, y: 0.73)
                    ],
                    color: "#203A72",
                    width: 2.2,
                    opacity: 0.78
                )
            ]
        case 56:
            return [
                stroke(
                    id: "review-56-a",
                    points: [
                        CGPoint(x: 0.14, y: 0.70),
                        CGPoint(x: 0.22, y: 0.69),
                        CGPoint(x: 0.30, y: 0.70)
                    ],
                    color: "#203A72",
                    width: 2.8,
                    opacity: 0.9
                ),
                stroke(
                    id: "review-56-b",
                    points: [
                        CGPoint(x: 0.15, y: 0.76),
                        CGPoint(x: 0.26, y: 0.77),
                        CGPoint(x: 0.35, y: 0.75)
                    ],
                    color: "#203A72",
                    width: 2.3,
                    opacity: 0.8
                )
            ]
        default:
            return []
        }
    }

    static func hasSeededReviewInk(documentID: String, page: Int) -> Bool {
        !seededReviewStrokes(documentID: documentID, page: page).isEmpty
    }

    // MARK: - Chemistry content

    private static var chemistryEvents: [TimelineEvent] {
        [
            TimelineEvent(
                id: "event-focus",
                timeText: "09:05",
                progress: 5.0 / 95.0,
                page: 48,
                kind: .marker,
                title: "重点标记",
                detail: "d 轨道分裂与配位场强度",
                focus: ReviewFocus(x: 0.58, y: 0.18, width: 0.30, height: 0.12),
                anchorIDs: ["anchor-focus"]
            ),
            TimelineEvent(
                id: "event-reading",
                timeText: "09:15",
                progress: 15.0 / 95.0,
                page: 45,
                kind: .reading,
                title: "阅读 PDF P45-P60",
                detail: "课堂讲义共 16 页",
                focus: ReviewFocus(x: 0.12, y: 0.22, width: 0.50, height: 0.08),
                anchorIDs: ["anchor-reading"]
            ),
            TimelineEvent(
                id: "event-note",
                timeText: "09:20",
                progress: 20.0 / 95.0,
                page: 52,
                kind: .note,
                title: "新增笔记 P6",
                detail: "八面体场与四面体场的能量差",
                focus: ReviewFocus(x: 0.16, y: 0.44, width: 0.38, height: 0.12),
                anchorIDs: ["anchor-note"]
            ),
            TimelineEvent(
                id: "event-question",
                timeText: "09:32",
                progress: 32.0 / 95.0,
                page: 52,
                kind: .marker,
                title: "疑问标记",
                detail: "为什么 Δo 随配体场增强而增大？",
                symbol: "questionmark.bubble.fill",
                colorHex: "#3E7CB1",
                focus: ReviewFocus(x: 0.54, y: 0.48, width: 0.34, height: 0.10),
                anchorIDs: ["anchor-question"]
            ),
            TimelineEvent(
                id: "event-review",
                timeText: "09:48",
                progress: 48.0 / 95.0,
                page: 56,
                kind: .marker,
                title: "待复习标记",
                detail: "课后回看 σ* 反键轨道",
                symbol: "flag.fill",
                colorHex: "#B45F45",
                focus: ReviewFocus(x: 0.12, y: 0.62, width: 0.36, height: 0.14),
                anchorIDs: ["anchor-review"]
            ),
            TimelineEvent(
                id: "event-highlight",
                timeText: "10:10",
                progress: 70.0 / 95.0,
                page: 48,
                kind: .highlight,
                title: "荧光笔高亮",
                detail: "配体场序列 I⁻ < Br⁻ < Cl⁻ < F⁻ < OH⁻ < H₂O",
                colorHex: "#C58B2A",
                focus: ReviewFocus(x: 0.18, y: 0.56, width: 0.62, height: 0.07),
                anchorIDs: ["anchor-highlight"]
            ),
            TimelineEvent(
                id: "event-summary",
                timeText: "10:25",
                progress: 85.0 / 95.0,
                page: 60,
                kind: .snapshot,
                title: "课堂总结快照",
                detail: "配位场理论 · 课堂板书",
                focus: ReviewFocus(x: 0.16, y: 0.24, width: 0.64, height: 0.46),
                anchorIDs: []
            )
        ]
    }

    private static var chemistryAnchors: [CanvasAnchor] {
        [
            CanvasAnchor(
                id: "anchor-focus",
                eventID: "event-focus",
                page: 48,
                x: 0.91,
                y: 0.18,
                symbol: "star.circle.fill",
                colorHex: "#C58B2A"
            ),
            CanvasAnchor(
                id: "anchor-reading",
                eventID: "event-reading",
                page: 45,
                x: 0.08,
                y: 0.70,
                symbol: "doc.circle.fill",
                colorHex: "#3E7CB1"
            ),
            CanvasAnchor(
                id: "anchor-note",
                eventID: "event-note",
                page: 52,
                x: 0.91,
                y: 0.48,
                symbol: "pencil.circle.fill",
                colorHex: "#557A63"
            ),
            CanvasAnchor(
                id: "anchor-question",
                eventID: "event-question",
                page: 52,
                x: 0.09,
                y: 0.55,
                symbol: "questionmark.circle.fill",
                colorHex: "#3E7CB1"
            ),
            CanvasAnchor(
                id: "anchor-review",
                eventID: "event-review",
                page: 56,
                x: 0.08,
                y: 0.30,
                symbol: "flag.circle.fill",
                colorHex: "#B45F45"
            ),
            CanvasAnchor(
                id: "anchor-highlight",
                eventID: "event-highlight",
                page: 48,
                x: 0.92,
                y: 0.64,
                symbol: "highlighter",
                colorHex: "#C58B2A"
            )
        ]
    }

    private static var chemistryClassroomStrokes: [ReviewInkStroke] {
        [
            stroke(
                id: "class-52-a",
                points: [
                    CGPoint(x: 0.18, y: 0.31),
                    CGPoint(x: 0.28, y: 0.29),
                    CGPoint(x: 0.38, y: 0.32)
                ],
                color: "#4C4C4C",
                width: 2.1
            ),
            stroke(
                id: "class-52-b",
                points: [
                    CGPoint(x: 0.19, y: 0.39),
                    CGPoint(x: 0.29, y: 0.38),
                    CGPoint(x: 0.36, y: 0.40)
                ],
                color: "#4C4C4C",
                width: 1.8
            ),
            stroke(
                id: "class-52-c",
                points: [
                    CGPoint(x: 0.22, y: 0.55),
                    CGPoint(x: 0.30, y: 0.54),
                    CGPoint(x: 0.37, y: 0.56),
                    CGPoint(x: 0.42, y: 0.53)
                ],
                color: "#365B69",
                width: 2.6
            ),
            stroke(
                id: "class-52-d",
                points: [
                    CGPoint(x: 0.24, y: 0.64),
                    CGPoint(x: 0.31, y: 0.63),
                    CGPoint(x: 0.39, y: 0.65)
                ],
                color: "#4C4C4C",
                width: 1.7
            )
        ]
    }

    private static var chemistryHighlights: [ReviewInkStroke] {
        [
            stroke(
                id: "highlight-48-a",
                points: [
                    CGPoint(x: 0.18, y: 0.57),
                    CGPoint(x: 0.42, y: 0.56),
                    CGPoint(x: 0.78, y: 0.58)
                ],
                color: "#F0C85A",
                width: 18,
                opacity: 0.34,
                isHighlighter: true
            ),
            stroke(
                id: "highlight-48-b",
                points: [
                    CGPoint(x: 0.18, y: 0.66),
                    CGPoint(x: 0.46, y: 0.65),
                    CGPoint(x: 0.62, y: 0.67)
                ],
                color: "#F0C85A",
                width: 16,
                opacity: 0.28,
                isHighlighter: true
            )
        ]
    }

    // MARK: - Generic archive content

    private static func archiveSession(
        id: String,
        courseID: String,
        courseName: String,
        title: String,
        documentTitle: String,
        documentID: String,
        daysAgo: Int,
        duration: Int,
        symbol: String,
        colorHex: String,
        range: ClosedRange<Int>
    ) -> ClassFlowSession {
        ClassFlowSession(
            id: id,
            courseID: courseID,
            courseName: courseName,
            documentID: documentID,
            documentTitle: documentTitle,
            title: title,
            date: Date().addingTimeInterval(-Double(daysAgo) * 86_400),
            durationMinutes: duration,
            symbol: symbol,
            colorHex: colorHex,
            pageRange: range,
            events: genericEvents(range: range),
            anchors: genericAnchors(range: range),
            endSummary: ClassFlowEndSummary(
                title: "\(courseName) · 课堂已保存",
                timeRange: String(
                    format: "09:00-%02d:%02d",
                    9 + duration / 60,
                    duration % 60
                ),
                durationText: "\(duration) 分钟",
                readingText: "PDF \(range.count) 页，新增 2 页笔记"
            )
        )
    }

    private static func genericEvents(range: ClosedRange<Int>) -> [TimelineEvent] {
        let pages = Array(range)
        let first = pages.first ?? range.lowerBound
        let second = pages[min(2, max(0, pages.count - 1))]
        let third = pages[min(5, max(0, pages.count - 1))]
        let fourth = pages[min(9, max(0, pages.count - 1))]
        let last = pages.last ?? range.upperBound

        return [
            TimelineEvent(
                id: "\(range)-focus",
                timeText: "09:05",
                progress: 0.06,
                page: first,
                kind: .marker,
                title: "重点标记",
                detail: "课堂推演的关键结论",
                focus: ReviewFocus(x: 0.55, y: 0.2, width: 0.32, height: 0.1),
                anchorIDs: ["\(range)-anchor-focus"]
            ),
            TimelineEvent(
                id: "\(range)-reading",
                timeText: "09:18",
                progress: 0.2,
                page: second,
                kind: .reading,
                title: "阅读讲义 P\(range.lowerBound)-P\(range.upperBound)",
                detail: "共 \(range.count) 页",
                focus: ReviewFocus(x: 0.12, y: 0.3, width: 0.5, height: 0.08),
                anchorIDs: []
            ),
            TimelineEvent(
                id: "\(range)-note",
                timeText: "09:34",
                progress: 0.4,
                page: third,
                kind: .note,
                title: "新增笔记",
                detail: "补充推导与例题",
                focus: ReviewFocus(x: 0.18, y: 0.46, width: 0.42, height: 0.12),
                anchorIDs: ["\(range)-anchor-note"]
            ),
            TimelineEvent(
                id: "\(range)-review",
                timeText: "10:02",
                progress: 0.66,
                page: fourth,
                kind: .marker,
                title: "待复习标记",
                detail: "课后回看这一段推导",
                symbol: "flag.fill",
                colorHex: "#B45F45",
                focus: ReviewFocus(x: 0.14, y: 0.6, width: 0.34, height: 0.12),
                anchorIDs: ["\(range)-anchor-review"]
            ),
            TimelineEvent(
                id: "\(range)-snapshot",
                timeText: "10:24",
                progress: 0.9,
                page: last,
                kind: .snapshot,
                title: "课堂总结快照",
                detail: "课堂板书与重点",
                focus: ReviewFocus(x: 0.16, y: 0.24, width: 0.64, height: 0.44),
                anchorIDs: []
            )
        ]
    }

    private static func genericAnchors(range: ClosedRange<Int>) -> [CanvasAnchor] {
        let pages = Array(range)
        let first = pages.first ?? range.lowerBound
        let third = pages[min(5, max(0, pages.count - 1))]
        let fourth = pages[min(9, max(0, pages.count - 1))]

        return [
            CanvasAnchor(
                id: "\(range)-anchor-focus",
                eventID: "\(range)-focus",
                page: first,
                x: 0.91,
                y: 0.2,
                symbol: "star.circle.fill",
                colorHex: "#C58B2A"
            ),
            CanvasAnchor(
                id: "\(range)-anchor-note",
                eventID: "\(range)-note",
                page: third,
                x: 0.09,
                y: 0.48,
                symbol: "pencil.circle.fill",
                colorHex: "#557A63"
            ),
            CanvasAnchor(
                id: "\(range)-anchor-review",
                eventID: "\(range)-review",
                page: fourth,
                x: 0.08,
                y: 0.3,
                symbol: "flag.circle.fill",
                colorHex: "#B45F45"
            )
        ]
    }

    private static func bodyLines(for session: ClassFlowSession, page: Int) -> [String] {
        if session.documentID == "chem-slides" {
            return [
                "配位场理论 · 八面体场",
                "d 轨道在配体场中的分裂",
                "Δo = 10 Dq",
                "强场配体与弱场配体序列",
                "高自旋与低自旋电子排布",
                "课堂例题：\(page) / \(session.pageRange.upperBound)"
            ]
        }

        return [
            session.courseName,
            session.title,
            "第 \(page) 页 · 课堂推演",
            "关键概念与例题",
            "课堂笔记与标注",
            "回顾页 \(page) / \(session.pageRange.upperBound)"
        ]
    }

    private static func genericClassroomStrokes(page: Int) -> [ReviewInkStroke] {
        [
            stroke(
                id: "generic-class-\(page)-a",
                points: [
                    CGPoint(x: 0.18, y: 0.30),
                    CGPoint(x: 0.30, y: 0.29),
                    CGPoint(x: 0.42, y: 0.31)
                ],
                color: "#4C4C4C",
                width: 2.0
            ),
            stroke(
                id: "generic-class-\(page)-b",
                points: [
                    CGPoint(x: 0.20, y: 0.44),
                    CGPoint(x: 0.34, y: 0.43),
                    CGPoint(x: 0.40, y: 0.46)
                ],
                color: "#365B69",
                width: 2.4
            ),
            stroke(
                id: "generic-class-\(page)-c",
                points: [
                    CGPoint(x: 0.22, y: 0.64),
                    CGPoint(x: 0.38, y: 0.63),
                    CGPoint(x: 0.48, y: 0.66)
                ],
                color: "#4C4C4C",
                width: 1.8
            )
        ]
    }

    private static func genericHighlights(page: Int) -> [ReviewInkStroke] {
        [
            stroke(
                id: "generic-highlight-\(page)",
                points: [
                    CGPoint(x: 0.18, y: 0.5),
                    CGPoint(x: 0.42, y: 0.49),
                    CGPoint(x: 0.7, y: 0.51)
                ],
                color: "#F0C85A",
                width: 17,
                opacity: 0.30,
                isHighlighter: true
            )
        ]
    }

    // MARK: - Helpers

    private static func stroke(
        id: String,
        points: [CGPoint],
        color: String,
        width: CGFloat,
        opacity: Double = 1,
        isHighlighter: Bool = false
    ) -> ReviewInkStroke {
        ReviewInkStroke(
            id: id,
            points: points,
            colorHex: color,
            width: width,
            opacity: opacity,
            isHighlighter: isHighlighter
        )
    }

    private static func date(hour: Int, minute: Int) -> Date {
        Calendar.current.date(
            bySettingHour: hour,
            minute: minute,
            second: 0,
            of: Date()
        ) ?? Date()
    }
}
