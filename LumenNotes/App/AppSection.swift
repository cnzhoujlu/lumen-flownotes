import Foundation

enum AppSection: String, CaseIterable, Identifiable, Hashable {
    case home
    case courses
    case classFlow
    case folders
    case notes
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "首页"
        case .courses: "课程"
        case .classFlow: "ClassFlow"
        case .folders: "我的文件夹"
        case .notes: "独立笔记"
        case .settings: "设置"
        }
    }

    var symbol: String {
        switch self {
        case .home: "house"
        case .courses: "book.closed"
        case .classFlow: "waveform.path.ecg"
        case .folders: "folder"
        case .notes: "doc.text"
        case .settings: "gear"
        }
    }

    var sidebarGroup: SidebarGroup {
        switch self {
        case .home, .courses, .classFlow:
            return .workspace
        case .folders, .notes:
            return .personal
        case .settings:
            return .settings
        }
    }
}

enum SidebarGroup: String, CaseIterable, Identifiable {
    case workspace
    case personal
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .workspace: "工作台"
        case .personal: "个人空间"
        case .settings: "偏好"
        }
    }

    var sections: [AppSection] {
        AppSection.allCases.filter { $0.sidebarGroup == self }
    }
}
