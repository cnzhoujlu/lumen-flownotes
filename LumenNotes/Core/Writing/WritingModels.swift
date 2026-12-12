import CoreTransferable
import Foundation
import PencilKit
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Tools

enum WritingTool: String, CaseIterable, Identifiable, Hashable {
    case lasso
    case pen
    case eraser
    case shapes
    case text
    case image
    case assets
    case ruler
    case more

    var id: String { rawValue }

    var title: String {
        switch self {
        case .lasso: "套索"
        case .pen: "笔"
        case .eraser: "橡皮"
        case .shapes: "图形"
        case .text: "文本"
        case .image: "图片"
        case .assets: "素材库"
        case .ruler: "尺子"
        case .more: "更多"
        }
    }

    var symbol: String {
        switch self {
        case .lasso: "lasso"
        case .pen: "pencil.tip"
        case .eraser: "eraser"
        case .shapes: "square.on.circle"
        case .text: "textformat"
        case .image: "photo"
        case .assets: "square.grid.2x2"
        case .ruler: "ruler"
        case .more: "ellipsis"
        }
    }

    var hasPanel: Bool {
        switch self {
        case .lasso, .pen, .eraser, .shapes, .more:
            return true
        case .text, .image, .assets, .ruler:
            return false
        }
    }

    var isCanvasTool: Bool {
        switch self {
        case .lasso, .pen, .eraser, .ruler:
            return true
        case .shapes, .text, .image, .assets, .more:
            return false
        }
    }

    var isObjectTool: Bool {
        switch self {
        case .shapes, .text, .image, .assets:
            return true
        case .lasso, .pen, .eraser, .ruler, .more:
            return false
        }
    }
}

enum BrushKind: String, CaseIterable, Identifiable, Hashable {
    case pen
    case pencil
    case highlighter
    case marker
    case watercolor
    case spray
    case brush
    case shapeRecognition

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pen: "钢笔"
        case .pencil: "铅笔"
        case .highlighter: "荧光笔"
        case .marker: "马克笔"
        case .watercolor: "水彩笔"
        case .spray: "喷漆笔"
        case .brush: "刷子"
        case .shapeRecognition: "图形识别"
        }
    }

    var symbol: String {
        switch self {
        case .pen: "pencil.tip"
        case .pencil: "pencil"
        case .highlighter: "highlighter"
        case .marker: "paintbrush.pointed"
        case .watercolor: "drop"
        case .spray: "aqi.medium"
        case .brush: "paintbrush"
        case .shapeRecognition: "square.on.circle"
        }
    }
}

enum EraserMode: String, CaseIterable, Identifiable {
    case pixel
    case stroke

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pixel: "精准擦除"
        case .stroke: "快速擦除"
        }
    }
}

enum LassoMode: String, CaseIterable, Identifiable {
    case rectangle
    case freehand

    var id: String { rawValue }

    var title: String {
        switch self {
        case .rectangle: "矩形套索"
        case .freehand: "自由套索"
        }
    }
}

enum LassoFilter: String, CaseIterable, Identifiable {
    case all
    case excludeHighlighter

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "全部笔迹"
        case .excludeHighlighter: "不选中荧光笔"
        }
    }
}

enum ShapeKind: String, CaseIterable, Identifiable, Hashable {
    case rectangle
    case circle
    case triangle
    case diamond
    case ellipse

    var id: String { rawValue }

    var title: String {
        switch self {
        case .rectangle: "矩形"
        case .circle: "圆形"
        case .triangle: "三角形"
        case .diamond: "菱形"
        case .ellipse: "椭圆形"
        }
    }

    var symbol: String {
        switch self {
        case .rectangle: "rectangle"
        case .circle: "circle"
        case .triangle: "triangle"
        case .diamond: "diamond"
        case .ellipse: "oval"
        }
    }
}

enum ArrowKind: String, CaseIterable, Identifiable, Hashable {
    case straightSingle
    case curvedSingle
    case straightDouble

    var id: String { rawValue }

    var title: String {
        switch self {
        case .straightSingle: "直线单箭头"
        case .curvedSingle: "曲线单箭头"
        case .straightDouble: "直线双箭头"
        }
    }

    var symbol: String {
        switch self {
        case .straightSingle: "arrow.right"
        case .curvedSingle: "arrow.turn.down.right"
        case .straightDouble: "arrow.left.and.right"
        }
    }
}

enum LinePattern: String, CaseIterable, Identifiable, Hashable {
    case solid
    case dashed

    var id: String { rawValue }
    var title: String { self == .solid ? "实线" : "虚线" }
}

enum FontDesignKind: String, CaseIterable, Identifiable, Hashable {
    case system
    case serif
    case rounded
    case monospaced

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "系统"
        case .serif: "衬线"
        case .rounded: "圆体"
        case .monospaced: "等宽"
        }
    }

    var design: Font.Design {
        switch self {
        case .system: .default
        case .serif: .serif
        case .rounded: .rounded
        case .monospaced: .monospaced
        }
    }
}

enum TextAlignmentKind: String, CaseIterable, Identifiable, Hashable {
    case leading
    case center
    case trailing

    var id: String { rawValue }

    var title: String {
        switch self {
        case .leading: "左对齐"
        case .center: "居中"
        case .trailing: "右对齐"
        }
    }

    var textAlignment: TextAlignment {
        switch self {
        case .leading: .leading
        case .center: .center
        case .trailing: .trailing
        }
    }

    var frameAlignment: Alignment {
        switch self {
        case .leading: .leading
        case .center: .center
        case .trailing: .trailing
        }
    }
}

enum ImageCropAspect: String, CaseIterable, Identifiable, Hashable {
    case original
    case square
    case portrait
    case landscape

    var id: String { rawValue }

    var title: String {
        switch self {
        case .original: "原始"
        case .square: "1:1"
        case .portrait: "3:4"
        case .landscape: "4:3"
        }
    }
}

enum PaperStyle: String, CaseIterable, Identifiable, Hashable, Codable {
    case plain
    case cream
    case lined
    case grid
    case dots

    var id: String { rawValue }

    var title: String {
        switch self {
        case .plain: "纯白"
        case .cream: "米白"
        case .lined: "横线"
        case .grid: "方格"
        case .dots: "点阵"
        }
    }

    var symbol: String {
        switch self {
        case .plain: "rectangle"
        case .cream: "sun.max"
        case .lined: "line.3.horizontal"
        case .grid: "grid"
        case .dots: "circle.grid.3x3"
        }
    }

    var background: Color {
        switch self {
        case .plain, .lined, .grid, .dots: Color.white
        case .cream: Color(red: 0.98, green: 0.96, blue: 0.90)
        }
    }

    var ruleColor: Color {
        switch self {
        case .lined: Color(red: 0.58, green: 0.70, blue: 0.82).opacity(0.42)
        case .grid: Color(red: 0.55, green: 0.66, blue: 0.76).opacity(0.30)
        case .dots: Color(red: 0.35, green: 0.42, blue: 0.50).opacity(0.32)
        case .plain, .cream: Color.clear
        }
    }
}

enum WritingToolbarEdge: String, CaseIterable, Identifiable, Hashable {
    case top
    case bottom
    case left
    case right

    var id: String { rawValue }

    var isHorizontal: Bool {
        self == .top || self == .bottom
    }
}

enum MoreTool: String, CaseIterable, Identifiable {
    case laser
    case stickyNote
    case photo
    case file
    case background
    case timer

    var id: String { rawValue }

    var title: String {
        switch self {
        case .laser: "激光笔"
        case .stickyNote: "便签"
        case .photo: "照片"
        case .file: "导入文件"
        case .background: "背景"
        case .timer: "计时器"
        }
    }

    var symbol: String {
        switch self {
        case .laser: "dot.radiowaves.left.and.right"
        case .stickyNote: "note.text"
        case .photo: "photo.on.rectangle"
        case .file: "doc.badge.plus"
        case .background: "rectangle.fill"
        case .timer: "timer"
        }
    }
}

// MARK: - Document

struct WritingDocument: Identifiable, Hashable, Codable {
    let id: String
    let courseID: String
    let courseName: String
    var title: String
    let symbol: String
    let colorHex: String
    let kind: ResourceKind
    let initialPage: Int
    let pageCount: Int

    var color: Color { Color(hex: colorHex) }

    var pageLabel: String {
        "P \(initialPage) / \(pageCount)"
    }
}

// MARK: - Canvas object

enum CanvasObjectKind: Equatable {
    case shape(ShapeKind)
    case arrow(ArrowKind)
    case text
    case image
}

struct CanvasObjectStyle: Equatable {
    var strokeHex = "#1C1C1E"
    var fillHex = "#3E7CB1"
    var fillEnabled = false
    var lineWidth: CGFloat = 2
    var linePattern: LinePattern = .solid
    var cornerRadius: CGFloat = 0
    var opacity: Double = 1
    var fontSize: CGFloat = 22
    var fontDesign: FontDesignKind = .system
    var isBold = false
    var isItalic = false
    var isUnderlined = false
    var alignment: TextAlignmentKind = .leading
    var textHex = "#1C1C1E"
    var textBackgroundHex = "#FFF2B8"
    var textBackgroundEnabled = false
    var cropAspect: ImageCropAspect = .original

    var strokeColor: Color { Color(hex: strokeHex) }
    var fillColor: Color { Color(hex: fillHex) }
    var textColor: Color { Color(hex: textHex) }
    var textBackgroundColor: Color { Color(hex: textBackgroundHex) }
}

struct CanvasObject: Identifiable, Equatable {
    let id: UUID
    var kind: CanvasObjectKind
    var center: CGPoint
    var size: CGSize
    var rotation: Double
    var style: CanvasObjectStyle
    var text: String
    var symbol: String
    var imageData: Data?

    init(
        id: UUID = UUID(),
        kind: CanvasObjectKind,
        center: CGPoint,
        size: CGSize,
        rotation: Double = 0,
        style: CanvasObjectStyle = CanvasObjectStyle(),
        text: String = "",
        symbol: String = "photo",
        imageData: Data? = nil
    ) {
        self.id = id
        self.kind = kind
        self.center = center
        self.size = size
        self.rotation = rotation
        self.style = style
        self.text = text
        self.symbol = symbol
        self.imageData = imageData
    }

    var frame: CGRect {
        CGRect(
            x: center.x - size.width / 2,
            y: center.y - size.height / 2,
            width: size.width,
            height: size.height
        )
    }

    func contains(_ point: CGPoint) -> Bool {
        frame.insetBy(dx: -8, dy: -8).contains(point)
    }
}

// MARK: - Assets

enum AssetCategory: String, CaseIterable, Identifiable, Hashable, Codable {
    case circuit
    case chemistry
    case geometry

    var id: String { rawValue }

    var title: String {
        switch self {
        case .circuit: "电路"
        case .chemistry: "化学"
        case .geometry: "几何"
        }
    }
}

struct AssetItem: Identifiable, Hashable, Codable, Transferable {
    let id: String
    let name: String
    let symbol: String
    let category: AssetCategory

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .json)
    }

    static let all: [AssetItem] = [
        AssetItem(id: "circuit-battery", name: "电池", symbol: "battery.100", category: .circuit),
        AssetItem(id: "circuit-resistor", name: "电阻", symbol: "rectangle.portrait", category: .circuit),
        AssetItem(id: "circuit-switch", name: "开关", symbol: "switch.2", category: .circuit),
        AssetItem(id: "circuit-ground", name: "接地", symbol: "arrow.down.to.line", category: .circuit),
        AssetItem(id: "chem-flask", name: "烧瓶", symbol: "flask", category: .chemistry),
        AssetItem(id: "chem-tube", name: "试管", symbol: "testtube.2", category: .chemistry),
        AssetItem(id: "chem-atom", name: "原子", symbol: "atom", category: .chemistry),
        AssetItem(id: "chem-drop", name: "试剂", symbol: "drop.fill", category: .chemistry),
        AssetItem(id: "geo-triangle", name: "三角", symbol: "triangle", category: .geometry),
        AssetItem(id: "geo-circle", name: "圆形", symbol: "circle", category: .geometry),
        AssetItem(id: "geo-square", name: "方形", symbol: "square", category: .geometry),
        AssetItem(id: "geo-diamond", name: "菱形", symbol: "diamond", category: .geometry)
    ]

    static func items(in category: AssetCategory) -> [AssetItem] {
        all.filter { $0.category == category }
    }
}

// MARK: - Multi-window

struct WritingWindowPayload: Codable, Hashable {
    let document: WritingDocument

    var documentID: String { document.id }
}

enum WritingActivity {
    static let type = "com.cnzhou.lumenotes.writing"

    static func make(document: WritingDocument) -> NSUserActivity {
        let activity = NSUserActivity(activityType: type)
        activity.title = "在 Lumen Notes 中继续书写"

        var info: [AnyHashable: Any] = ["documentID": document.id]
        if let data = try? JSONEncoder().encode(document) {
            info["documentData"] = data
        }
        activity.userInfo = info
        return activity
    }

    static func document(from activity: NSUserActivity) -> WritingDocument? {
        if let data = activity.userInfo?["documentData"] as? Data,
           let document = try? JSONDecoder().decode(WritingDocument.self, from: data) {
            return document
        }

        guard let documentID = activity.userInfo?["documentID"] as? String else {
            return nil
        }
        return MockWritingLibrary.document(withID: documentID)
    }
}
