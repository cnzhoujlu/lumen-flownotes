import Foundation
import SwiftUI

// MARK: - Course

struct Course: Identifiable, Hashable {
    let id: String
    let name: String
    let teacher: String
    let symbol: String
    let colorHex: String
    let noteCount: Int
    let fileCount: Int
    let resources: [CourseResource]

    var color: Color { Color(hex: colorHex) }

    var resourceSummary: String {
        "\(noteCount) 本笔记 · \(fileCount) 文件"
    }
}

// MARK: - Course resource

enum ResourceKind: String, CaseIterable, Identifiable, Hashable, Codable {
    case notebook
    case document
    case whiteboard

    var id: String { rawValue }

    var title: String {
        switch self {
        case .notebook: "笔记本"
        case .document: "文档"
        case .whiteboard: "白板"
        }
    }

    var symbol: String {
        switch self {
        case .notebook: "pencil.and.scribble"
        case .document: "doc.text"
        case .whiteboard: "rectangle.on.rectangle"
        }
    }
}

struct CourseResource: Identifiable, Hashable {
    let id: String
    let title: String
    let kind: ResourceKind
    let updatedAt: Date
    let pageCount: Int
    let courseID: String

    var metadata: String {
        switch kind {
        case .notebook:
            return "\(pageCount) 页笔记"
        case .document:
            return "\(pageCount) 页 PDF"
        case .whiteboard:
            return "\(pageCount) 页白板"
        }
    }
}

enum ResourceFilter: String, CaseIterable, Identifiable, Hashable {
    case all
    case notebooks
    case documents
    case whiteboards

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "全部"
        case .notebooks: "笔记本"
        case .documents: "文档"
        case .whiteboards: "白板"
        }
    }

    func includes(_ resource: CourseResource) -> Bool {
        switch self {
        case .all:
            return true
        case .notebooks:
            return resource.kind == .notebook
        case .documents:
            return resource.kind == .document
        case .whiteboards:
            return resource.kind == .whiteboard
        }
    }
}

// MARK: - Activity

enum ActivityKind: String, Hashable {
    case note
    case document
    case classFlow
    case whiteboard

    var symbol: String {
        switch self {
        case .note: "pencil"
        case .document: "doc.text"
        case .classFlow: "waveform.path.ecg"
        case .whiteboard: "rectangle.on.rectangle"
        }
    }

    var tint: Color {
        switch self {
        case .note: .orange
        case .document: .blue
        case .classFlow: .teal
        case .whiteboard: .purple
        }
    }
}

struct RecentActivity: Identifiable, Hashable {
    let id: String
    let title: String
    let courseName: String
    let kind: ActivityKind
    let date: Date

    var relativeTime: String {
        RelativeTime.string(from: date)
    }
}

// MARK: - ClassFlow

struct ClassFlowSnapshot: Identifiable, Hashable {
    let id: String
    let courseName: String
    let title: String
    let date: Date
    let durationMinutes: Int
    let symbol: String
    let colorHex: String

    var color: Color { Color(hex: colorHex) }

    var durationText: String {
        "\(durationMinutes) 分钟"
    }

    var dateText: String {
        date.formatted(.dateTime.month(.abbreviated).day())
    }
}

// MARK: - Upcoming class

struct UpcomingClass: Identifiable, Hashable {
    let id: String
    let courseName: String
    let teacher: String
    let room: String
    let startDate: Date
    let symbol: String
    let colorHex: String

    var color: Color { Color(hex: colorHex) }

    var startText: String {
        startDate.formatted(.dateTime.weekday(.abbreviated).hour().minute())
    }

    func countdown(at date: Date = .now) -> String {
        let remaining = max(0, Int(startDate.timeIntervalSince(date)))
        let hours = remaining / 3_600
        let minutes = (remaining % 3_600) / 60
        let seconds = remaining % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}

// MARK: - Continue learning

struct ContinueLearning {
    let course: Course
    let resource: CourseResource
    let lastStudiedAt: Date
    let pdfPage: Int
    let notePage: Int

    var subtitle: String {
        "\(course.name) (PDF P\(pdfPage) + 笔记 P\(notePage))"
    }

    var lastStudiedText: String {
        "上次学习：\(RelativeTime.string(from: lastStudiedAt))"
    }
}

// MARK: - User

struct UserProfile: Hashable {
    let name: String
    let email: String
    let plan: String
    let avatarKey: String?

    init(
        name: String,
        email: String,
        plan: String,
        avatarKey: String? = nil
    ) {
        self.name = name
        self.email = email
        self.plan = plan
        self.avatarKey = avatarKey
    }

    var initials: String {
        let compacted = name.filter { !$0.isWhitespace }
        return String(compacted.prefix(2))
    }

    var emailDisplay: String {
        email.isEmpty ? "未绑定邮箱" : email
    }
}

// MARK: - Search

struct ResourceHit: Identifiable {
    let course: Course
    let resource: CourseResource

    var id: String { "\(course.id)-\(resource.id)" }
}

// MARK: - Relative time

enum RelativeTime {
    static func string(from date: Date, now: Date = .now) -> String {
        let seconds = max(0, now.timeIntervalSince(date))

        if seconds < 45 {
            return "刚刚"
        }
        if seconds < 3_600 {
            return "\(max(1, Int(seconds / 60))) 分钟前"
        }
        if seconds < 86_400 {
            return "\(Int(seconds / 3_600)) 小时前"
        }

        let days = Int(seconds / 86_400)
        if days == 1 {
            return "昨天"
        }
        if days < 7 {
            return "\(days) 天前"
        }
        return date.formatted(.dateTime.month(.abbreviated).day())
    }
}
