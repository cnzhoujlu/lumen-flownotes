import Combine
import Foundation
import PDFKit
import PencilKit
import SwiftUI

final class WritingPageContent {
    var drawing: PKDrawing
    var objects: [CanvasObject]
    let history: EditorHistory

    init(
        drawing: PKDrawing = PKDrawing(),
        objects: [CanvasObject] = [],
        history: EditorHistory? = nil
    ) {
        self.drawing = drawing
        self.objects = objects
        self.history = history ?? EditorHistory(
            initial: EditorSnapshot(drawing: drawing, objects: objects)
        )
    }

    func copy() -> WritingPageContent {
        let copiedDrawing = (try? PKDrawing(data: drawing.dataRepresentation())) ?? drawing
        return WritingPageContent(
            drawing: copiedDrawing,
            objects: objects,
            history: EditorHistory(
                initial: EditorSnapshot(drawing: copiedDrawing, objects: objects)
            )
        )
    }
}

struct WritingTab: Identifiable {
    let id: UUID
    var document: WritingDocument
    var pages: [Int: WritingPageContent]
    var currentPage: Int
    var backgroundPDFData: Data?
    var sourceName: String?
    var sourceSize: Int?
    var paperStyle: PaperStyle

    init(
        id: UUID = UUID(),
        document: WritingDocument,
        drawing: PKDrawing = PKDrawing(),
        objects: [CanvasObject] = [],
        currentPage: Int? = nil,
        history: EditorHistory? = nil,
        backgroundPDFData: Data? = nil,
        sourceName: String? = nil,
        sourceSize: Int? = nil,
        paperStyle: PaperStyle = .plain
    ) {
        let page = currentPage ?? document.initialPage
        self.id = id
        self.document = document
        self.currentPage = page
        self.backgroundPDFData = backgroundPDFData
        self.sourceName = sourceName
        self.sourceSize = sourceSize
        self.paperStyle = paperStyle
        self.pages = [
            page: WritingPageContent(
                drawing: drawing,
                objects: objects,
                history: history
            )
        ]
    }

    mutating func content(for page: Int) -> WritingPageContent {
        if let existing = pages[page] {
            return existing
        }
        let content = WritingPageContent()
        pages[page] = content
        return content
    }
}

@MainActor
final class WritingWorkspace: ObservableObject {
    @Published private(set) var tabs: [WritingTab]
    @Published private(set) var activeTabID: UUID
    @Published private(set) var canUndo = false
    @Published private(set) var canRedo = false

    let state: DrawingState
    let engine: CanvasEngine
    private var persistTask: Task<Void, Never>?

    init(
        documents: [WritingDocument],
        preferredDocumentID: String? = nil,
        initialPage: Int? = nil
    ) {
        let fallback = WritingDocument(
            id: "blank-note",
            courseID: "",
            courseName: "Lumen Notes",
            title: "空白笔记",
            symbol: ResourceKind.notebook.symbol,
            colorHex: "#3F5FD8",
            kind: .notebook,
            initialPage: 1,
            pageCount: 12
        )
        let resolved = documents.isEmpty ? [fallback] : documents
        let chosen = resolved.first { $0.id == preferredDocumentID } ?? resolved[0]

        let restoredWorkspace = WritingSnapshotStore.load()
        var initialTabs = restoredWorkspace.map(WritingSnapshotStore.restore) ?? []
        if initialTabs.isEmpty {
            initialTabs = [WritingTab(document: chosen)]
        } else if !initialTabs.contains(where: { $0.document.id == chosen.id }) {
            initialTabs.append(WritingTab(document: chosen))
        }

        let chosenIndex = initialTabs.firstIndex { $0.document.id == chosen.id }
        let restoredIndex = restoredWorkspace?.activeTabID
            .flatMap(UUID.init(uuidString:))
            .flatMap { id in initialTabs.firstIndex { $0.id == id } }
        let preferredIndex: Int
        if preferredDocumentID != nil, let chosenIndex {
            preferredIndex = chosenIndex
        } else {
            preferredIndex = restoredIndex ?? chosenIndex ?? 0
        }
        let requestedPage = min(
            max(initialPage ?? initialTabs[preferredIndex].currentPage, 1),
            max(1, chosen.pageCount)
        )
        initialTabs[preferredIndex].currentPage = requestedPage
        let initialTab = initialTabs[preferredIndex]

        // Restored tabs retain their open order. New documents append.
        tabs = initialTabs
        activeTabID = initialTab.id
        state = DrawingState()
        engine = CanvasEngine()

        let content = initialTab.pages[requestedPage]
            ?? WritingPageContent()
        state.currentPage = requestedPage
        state.pageCount = chosen.pageCount
        state.paperStyle = initialTab.paperStyle
        state.objects = content.objects
        engine.setDrawing(content.drawing)

        engine.onStrokeCommitted = { [weak self] in
            self?.commitSnapshot()
        }
    }

    var activeTab: WritingTab {
        tabs.first { $0.id == activeTabID } ?? tabs[0]
    }

    var activeDocument: WritingDocument {
        activeTab.document
    }

    var activePageContent: WritingPageContent? {
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return nil }
        let page = tabs[index].currentPage
        return tabs[index].pages[page]
    }

    var exportText: String {
        "\(activeDocument.title)\n\(activeDocument.courseName)\nP \(state.currentPage) / \(state.pageCount)"
    }

    private var activeIndex: Int {
        tabs.firstIndex { $0.id == activeTabID } ?? 0
    }

    func openDocument(_ document: WritingDocument, page: Int? = nil) {
        if let existing = tabs.first(where: { $0.document.id == document.id }) {
            switchToTab(existing.id)
            if let page {
                setPage(page)
            }
            return
        }

        saveCurrentPage()
        var newTab = WritingTab(
            document: document,
            currentPage: page ?? document.initialPage
        )
        let content = newTab.content(for: newTab.currentPage)
        tabs.append(newTab)
        activeTabID = newTab.id

        state.currentPage = min(max(newTab.currentPage, 1), max(1, document.pageCount))
        state.pageCount = document.pageCount
        state.paperStyle = newTab.paperStyle
        state.objects = content.objects
        state.clearSelection()
        state.editingTextObjectID = nil
        engine.setDrawing(content.drawing)
        updateHistoryFlags()
        objectWillChange.send()
        persist()
    }

    func switchToTab(_ id: UUID) {
        guard id != activeTabID,
              let index = tabs.firstIndex(where: { $0.id == id })
        else { return }

        saveCurrentPage()
        activeTabID = id
        let page = tabs[index].currentPage
        let content = tabs[index].content(for: page)

        state.objects = content.objects
        state.currentPage = page
        state.pageCount = tabs[index].document.pageCount
        state.paperStyle = tabs[index].paperStyle
        state.clearSelection()
        state.editingTextObjectID = nil
        state.isWriting = false
        state.expandedTool = nil

        engine.setDrawing(content.drawing)
        updateHistoryFlags()
        persist()
    }

    func commitSnapshot() {
        saveCurrentPage()
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }

        let content = tabs[index].content(for: tabs[index].currentPage)
        let snapshot = EditorSnapshot(
            drawing: copyDrawing(engine.currentDrawing),
            objects: state.objects
        )
        content.drawing = snapshot.drawing
        content.objects = snapshot.objects
        content.history.record(snapshot)
        updateHistoryFlags()
        objectWillChange.send()
        persist()
    }

    func undo() {
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }
        let content = tabs[index].content(for: tabs[index].currentPage)
        let current = EditorSnapshot(
            drawing: copyDrawing(engine.currentDrawing),
            objects: state.objects
        )
        guard let snapshot = content.history.undo(current: current) else { return }
        apply(snapshot, at: index)
    }

    func redo() {
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }
        let content = tabs[index].content(for: tabs[index].currentPage)
        let current = EditorSnapshot(
            drawing: copyDrawing(engine.currentDrawing),
            objects: state.objects
        )
        guard let snapshot = content.history.redo(current: current) else { return }
        apply(snapshot, at: index)
    }

    func closeTab(_ id: UUID) {
        guard tabs.count > 1,
              let index = tabs.firstIndex(where: { $0.id == id })
        else { return }

        let wasActive = id == activeTabID
        saveCurrentPage()
        tabs.remove(at: index)

        if wasActive {
            let nextIndex = min(index, tabs.count - 1)
            switchToTab(tabs[nextIndex].id)
        }
        objectWillChange.send()
        persist()
    }

    @discardableResult
    func importPDF(data: Data, title: String) -> Bool {
        guard let pdf = PDFDocument(data: data), pdf.pageCount > 0 else { return false }

        saveCurrentPage()
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let document = WritingDocument(
            id: "pdf-\(UUID().uuidString)",
            courseID: activeDocument.courseID,
            courseName: activeDocument.courseName,
            title: trimmedTitle.isEmpty ? "导入的 PDF" : trimmedTitle,
            symbol: ResourceKind.document.symbol,
            colorHex: activeDocument.colorHex,
            kind: .document,
            initialPage: 1,
            pageCount: pdf.pageCount
        )

        var newTab = WritingTab(
            document: document,
            currentPage: 1,
            backgroundPDFData: data,
            sourceName: trimmedTitle.isEmpty ? "导入的 PDF" : trimmedTitle,
            sourceSize: data.count
        )
        let content = newTab.content(for: 1)
        tabs.append(newTab)
        activeTabID = newTab.id
        state.currentPage = 1
        state.pageCount = document.pageCount
        state.paperStyle = newTab.paperStyle
        state.objects = content.objects
        state.clearSelection()
        state.editingTextObjectID = nil
        engine.setDrawing(content.drawing)
        updateHistoryFlags()
        objectWillChange.send()
        persist()
        return true
    }

    func reorderTab(_ id: UUID, before destinationID: UUID) {
        guard id != destinationID,
              let sourceIndex = tabs.firstIndex(where: { $0.id == id }),
              let destinationIndex = tabs.firstIndex(where: { $0.id == destinationID })
        else { return }

        let tab = tabs.remove(at: sourceIndex)
        let insertionIndex = destinationIndex > sourceIndex
            ? destinationIndex - 1
            : destinationIndex
        tabs.insert(tab, at: min(max(0, insertionIndex), tabs.count))
        objectWillChange.send()
        persist()
    }

    func updateActiveSource(name: String, size: Int?) {
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }
        tabs[index].sourceName = name
        tabs[index].sourceSize = size
        objectWillChange.send()
        persist()
    }

    func setPaperStyle(_ style: PaperStyle) {
        state.paperStyle = style
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }
        tabs[index].paperStyle = style
        objectWillChange.send()
        persist()
    }

    func moveTab(_ id: UUID, to course: Course) {
        guard let index = tabs.firstIndex(where: { $0.id == id }) else { return }
        let document = tabs[index].document
        tabs[index].document = WritingDocument(
            id: document.id,
            courseID: course.id,
            courseName: course.name,
            title: document.title,
            symbol: document.symbol,
            colorHex: course.colorHex,
            kind: document.kind,
            initialPage: document.initialPage,
            pageCount: document.pageCount
        )
        objectWillChange.send()
        persist()
    }

    func renameActive(to title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let index = tabs.firstIndex(where: { $0.id == activeTabID })
        else { return }

        tabs[index].document.title = trimmed
        objectWillChange.send()
        persist()
    }

    func duplicateActiveTab() {
        saveCurrentPage()
        let sourceIndex = activeIndex
        let source = tabs[sourceIndex]
        let duplicatedDocument = WritingDocument(
            id: "copy-\(UUID().uuidString)",
            courseID: source.document.courseID,
            courseName: source.document.courseName,
            title: "\(source.document.title) 副本",
            symbol: source.document.symbol,
            colorHex: source.document.colorHex,
            kind: source.document.kind,
            initialPage: source.currentPage,
            pageCount: source.document.pageCount
        )

        var newTab = WritingTab(
            document: duplicatedDocument,
            currentPage: source.currentPage
        )
        newTab.pages = source.pages.mapValues { $0.copy() }
        newTab.currentPage = source.currentPage
        newTab.backgroundPDFData = source.backgroundPDFData
        newTab.sourceName = source.sourceName
        newTab.sourceSize = source.sourceSize
        newTab.paperStyle = source.paperStyle

        tabs.insert(newTab, at: sourceIndex + 1)
        activeTabID = newTab.id
        let content = newTab.content(for: newTab.currentPage)
        state.objects = content.objects
        state.currentPage = newTab.currentPage
        state.pageCount = newTab.document.pageCount
        state.paperStyle = newTab.paperStyle
        state.clearSelection()
        engine.setDrawing(content.drawing)
        updateHistoryFlags()
        objectWillChange.send()
        persist()
    }

    func setPage(_ page: Int) {
        let clamped = min(max(1, page), max(1, state.pageCount))
        guard clamped != state.currentPage else { return }

        saveCurrentPage()
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }

        tabs[index].currentPage = clamped
        state.currentPage = clamped
        let content = tabs[index].content(for: clamped)
        state.objects = content.objects
        state.clearSelection()
        state.editingTextObjectID = nil
        state.isWriting = false
        engine.setDrawing(content.drawing)
        updateHistoryFlags()
        objectWillChange.send()
        persist()
    }

    private func saveCurrentPage() {
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }
        let content = tabs[index].content(for: tabs[index].currentPage)
        content.drawing = copyDrawing(engine.currentDrawing)
        content.objects = state.objects
        tabs[index].currentPage = state.currentPage
    }

    private func apply(_ snapshot: EditorSnapshot, at index: Int) {
        let page = tabs[index].currentPage
        let content = tabs[index].content(for: page)
        let drawing = copyDrawing(snapshot.drawing)
        content.drawing = drawing
        content.objects = snapshot.objects
        state.objects = snapshot.objects
        state.clearSelection()
        state.editingTextObjectID = nil
        state.isWriting = false
        engine.setDrawing(drawing)
        updateHistoryFlags()
        objectWillChange.send()
        persist()
    }

    func flushPersistence() {
        persistTask?.cancel()
        persistTask = nil
        WritingSnapshotStore.save(tabs: tabs, activeTabID: activeTabID)
    }

    private func persist() {
        // Strokes commit frequently. Coalesce writes so a long ink session
        // does not re-encode every document on every stroke.
        persistTask?.cancel()
        persistTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 450_000_000)
            guard !Task.isCancelled, let self else { return }
            WritingSnapshotStore.save(tabs: self.tabs, activeTabID: self.activeTabID)
        }
    }

    private func updateHistoryFlags() {
        guard let content = activePageContent else {
            canUndo = false
            canRedo = false
            return
        }
        canUndo = content.history.canUndo
        canRedo = content.history.canRedo
    }

    private func copyDrawing(_ drawing: PKDrawing) -> PKDrawing {
        (try? PKDrawing(data: drawing.dataRepresentation())) ?? drawing
    }
}
