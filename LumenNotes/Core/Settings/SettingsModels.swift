import Foundation

enum DefaultLandingPage: String, CaseIterable, Identifiable, Hashable {
    case home
    case lastDocument

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "首页"
        case .lastDocument: "上次未关闭的文档"
        }
    }
}

enum AutoLockOption: String, CaseIterable, Identifiable, Hashable {
    case never
    case oneMinute
    case fiveMinutes
    case system

    var id: String { rawValue }

    var title: String {
        switch self {
        case .never: "永不"
        case .oneMinute: "1 分钟"
        case .fiveMinutes: "5 分钟"
        case .system: "跟随系统"
        }
    }
}

enum ToolbarPositionPreference: String, CaseIterable, Identifiable, Hashable {
    case bottom
    case side
    case free

    var id: String { rawValue }

    var title: String {
        switch self {
        case .bottom: "吸附屏幕底部"
        case .side: "吸附屏幕侧边"
        case .free: "自由悬浮"
        }
    }
}

enum ToolbarModePreference: String, CaseIterable, Identifiable, Hashable {
    case full
    case split
    case minimal

    var id: String { rawValue }

    var title: String {
        switch self {
        case .full: "完整单条"
        case .split: "双段式悬浮"
        case .minimal: "极简模式"
        }
    }
}

enum DoubleTapCanvasAction: String, CaseIterable, Identifiable, Hashable {
    case none
    case markerMenu
    case undo

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: "无操作"
        case .markerMenu: "呼出快捷标记菜单"
        case .undo: "撤销上一步"
        }
    }
}

enum PencilDoubleTapAction: String, CaseIterable, Identifiable, Hashable {
    case none
    case toggleEraser
    case markFocus
    case markerMenu

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: "无操作"
        case .toggleEraser: "切换笔 / 橡皮"
        case .markFocus: "打重点标记"
        case .markerMenu: "弹出标记菜单"
        }
    }
}

enum ClassFlowMarkerShortcut: String, CaseIterable, Identifiable, Hashable {
    case pencilDoubleTap
    case canvasDoubleTap
    case screenEdgeSwipe
    case toolbarOnly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pencilDoubleTap: "双击 Apple Pencil"
        case .canvasDoubleTap: "双击画布"
        case .screenEdgeSwipe: "屏幕边缘滑动"
        case .toolbarOnly: "仅在悬浮工具栏显示"
        }
    }
}

enum SettingsAppIcon: String, CaseIterable, Identifiable, Hashable {
    case lumen
    case midnight
    case paper
    case mono

    var id: String { rawValue }

    var title: String {
        switch self {
        case .lumen: "Lumen"
        case .midnight: "Midnight"
        case .paper: "Paper"
        case .mono: "Mono"
        }
    }

    var symbol: String {
        switch self {
        case .lumen: "sun.max.fill"
        case .midnight: "moon.stars.fill"
        case .paper: "doc.text.fill"
        case .mono: "circle.lefthalf.filled"
        }
    }

    var colorHex: String {
        switch self {
        case .lumen: "#3F5FD8"
        case .midnight: "#20233A"
        case .paper: "#D5C7A8"
        case .mono: "#5A5A5E"
        }
    }

    var accentHex: String {
        switch self {
        case .lumen: "#E9EEFF"
        case .midnight: "#B9C4FF"
        case .paper: "#5C4D32"
        case .mono: "#F1F1F1"
        }
    }
}
