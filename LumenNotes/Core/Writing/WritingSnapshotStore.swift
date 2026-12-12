import Foundation
import PencilKit

struct WritingStoredWorkspace: Codable {
    var version = 1
    var tabs: [WritingStoredTab]
    var activeTabID: String?
}

struct WritingStoredTab: Codable {
    var document: WritingDocument
    var currentPage: Int
    var pages: [WritingStoredPage]
    var backgroundPDFData: Data?
    var sourceName: String?
    var sourceSize: Int?
    var paperStyle: String?
}

struct WritingStoredPage: Codable {
    var page: Int
    var drawing: Data
    var objects: [WritingStoredObject]
}

struct WritingStoredObject: Codable {
    var id: String
    var kind: String
    var shape: String?
    var arrow: String?
    var centerX: Double
    var centerY: Double
    var width: Double
    var height: Double
    var rotation: Double
    var style: WritingStoredStyle
    var text: String
    var symbol: String
    var imageData: Data?
}

struct WritingStoredStyle: Codable {
    var strokeHex: String
    var fillHex: String
    var fillEnabled: Bool
    var lineWidth: Double
    var linePattern: String
    var cornerRadius: Double
    var opacity: Double
    var fontSize: Double
    var fontDesign: String
    var isBold: Bool
    var isItalic: Bool
    var isUnderlined: Bool
    var alignment: String
    var textHex: String
    var textBackgroundHex: String
    var textBackgroundEnabled: Bool
    var cropAspect: String
}

enum WritingSnapshotStore {
    private static let key = "lumen.writing.workspace.v1"
    private static let defaults = UserDefaults.standard

    static func load() -> WritingStoredWorkspace? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(WritingStoredWorkspace.self, from: data)
    }

    static func save(tabs: [WritingTab], activeTabID: UUID?) {
        let stored = WritingStoredWorkspace(
            tabs: tabs.map { tab in
                WritingStoredTab(
                    document: tab.document,
                    currentPage: tab.currentPage,
                    pages: tab.pages.map { page, content in
                        WritingStoredPage(
                            page: page,
                            drawing: content.drawing.dataRepresentation(),
                            objects: content.objects.map(storedObject)
                        )
                    },
                    backgroundPDFData: tab.backgroundPDFData,
                    sourceName: tab.sourceName,
                    sourceSize: tab.sourceSize,
                    paperStyle: tab.paperStyle.rawValue
                )
            },
            activeTabID: activeTabID?.uuidString
        )
        guard let data = try? JSONEncoder().encode(stored) else { return }
        defaults.set(data, forKey: key)
    }

    static func restore(_ stored: WritingStoredWorkspace) -> [WritingTab] {
        stored.tabs.map { storedTab in
            var tab = WritingTab(
                document: storedTab.document,
                currentPage: storedTab.currentPage,
                backgroundPDFData: storedTab.backgroundPDFData,
                sourceName: storedTab.sourceName,
                sourceSize: storedTab.sourceSize,
                paperStyle: PaperStyle(rawValue: storedTab.paperStyle ?? "") ?? .plain
            )
            tab.pages = Dictionary(
                uniqueKeysWithValues: storedTab.pages.map { storedPage in
                    let drawing = (try? PKDrawing(data: storedPage.drawing)) ?? PKDrawing()
                    let objects = storedPage.objects.map(canvasObject)
                    let content = WritingPageContent(
                        drawing: drawing,
                        objects: objects
                    )
                    return (storedPage.page, content)
                }
            )
            if tab.pages[tab.currentPage] == nil {
                tab.pages[tab.currentPage] = WritingPageContent()
            }
            return tab
        }
    }

    private static func storedObject(_ object: CanvasObject) -> WritingStoredObject {
        let kind: String
        let shape: String?
        let arrow: String?

        switch object.kind {
        case .shape(let shapeKind):
            kind = "shape"
            shape = shapeKind.rawValue
            arrow = nil
        case .arrow(let arrowKind):
            kind = "arrow"
            shape = nil
            arrow = arrowKind.rawValue
        case .text:
            kind = "text"
            shape = nil
            arrow = nil
        case .image:
            kind = "image"
            shape = nil
            arrow = nil
        }

        let style = object.style
        return WritingStoredObject(
            id: object.id.uuidString,
            kind: kind,
            shape: shape,
            arrow: arrow,
            centerX: Double(object.center.x),
            centerY: Double(object.center.y),
            width: Double(object.size.width),
            height: Double(object.size.height),
            rotation: object.rotation,
            style: WritingStoredStyle(
                strokeHex: style.strokeHex,
                fillHex: style.fillHex,
                fillEnabled: style.fillEnabled,
                lineWidth: Double(style.lineWidth),
                linePattern: style.linePattern.rawValue,
                cornerRadius: Double(style.cornerRadius),
                opacity: style.opacity,
                fontSize: Double(style.fontSize),
                fontDesign: style.fontDesign.rawValue,
                isBold: style.isBold,
                isItalic: style.isItalic,
                isUnderlined: style.isUnderlined,
                alignment: style.alignment.rawValue,
                textHex: style.textHex,
                textBackgroundHex: style.textBackgroundHex,
                textBackgroundEnabled: style.textBackgroundEnabled,
                cropAspect: style.cropAspect.rawValue
            ),
            text: object.text,
            symbol: object.symbol,
            imageData: object.imageData
        )
    }

    private static func canvasObject(_ stored: WritingStoredObject) -> CanvasObject {
        let kind: CanvasObjectKind
        switch stored.kind {
        case "shape":
            kind = .shape(ShapeKind(rawValue: stored.shape ?? "") ?? .rectangle)
        case "arrow":
            kind = .arrow(ArrowKind(rawValue: stored.arrow ?? "") ?? .straightSingle)
        case "text":
            kind = .text
        default:
            kind = .image
        }

        var style = CanvasObjectStyle()
        style.strokeHex = stored.style.strokeHex
        style.fillHex = stored.style.fillHex
        style.fillEnabled = stored.style.fillEnabled
        style.lineWidth = CGFloat(stored.style.lineWidth)
        style.linePattern = LinePattern(rawValue: stored.style.linePattern) ?? .solid
        style.cornerRadius = CGFloat(stored.style.cornerRadius)
        style.opacity = stored.style.opacity
        style.fontSize = CGFloat(stored.style.fontSize)
        style.fontDesign = FontDesignKind(rawValue: stored.style.fontDesign) ?? .system
        style.isBold = stored.style.isBold
        style.isItalic = stored.style.isItalic
        style.isUnderlined = stored.style.isUnderlined
        style.alignment = TextAlignmentKind(rawValue: stored.style.alignment) ?? .leading
        style.textHex = stored.style.textHex
        style.textBackgroundHex = stored.style.textBackgroundHex
        style.textBackgroundEnabled = stored.style.textBackgroundEnabled
        style.cropAspect = ImageCropAspect(rawValue: stored.style.cropAspect) ?? .original

        return CanvasObject(
            id: UUID(uuidString: stored.id) ?? UUID(),
            kind: kind,
            center: CGPoint(x: CGFloat(stored.centerX), y: CGFloat(stored.centerY)),
            size: CGSize(width: CGFloat(stored.width), height: CGFloat(stored.height)),
            rotation: stored.rotation,
            style: style,
            text: stored.text,
            symbol: stored.symbol,
            imageData: stored.imageData
        )
    }
}
