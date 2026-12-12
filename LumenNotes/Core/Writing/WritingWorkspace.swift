import Combine
import Foundation
import PencilKit
import SwiftUI

struct WritingTab: Identifiable {
    let id: UUID
    var document: WritingDocument
    var drawing: PKDrawing
    var objects: [CanvasObject]
    var currentPage: Int
    var history: EditorHistory

    init(
        id: UUID = UUID(),
        document: WritingDocument,
        drawing: PKDrawing = PKDrawing(),
        objects: [CanvasObject] = [],
        currentPage: Int? = nil,
        history: EditorHistory? = nil
    ) {
        let page = currentPage ?? document.initialPage
        self.id = id
        self.document = document
        self.drawing = drawing
        self.objects = objects
        self.currentPage = page
        self.history = history ?? EditorHistory(
            initial: EditorSnapshot(drawing: drawing, objects: objects)
        )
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
        let initialTabs = resolved.map { WritingTab(document: $0) }
        let preferredIndex = resolved.firstIndex { $0.id == preferredDocumentID } ?? 0
        let activeTab = initialTabs[preferredIndex]
        let activePage = min(
            max(initialPage ?? activeTab.currentPage, 1),
            max(1, activeTab.document.pageCount)
        )

        tabs = initialTabs
        activeTabID = activeTab.id
        state = DrawingState()
        engine = CanvasEngine()

        tabs[preferredIndex].currentPage = activePage
        state.currentPage = activePage
        state.pageCount = activeTab.document.pageCount
        state.objects = activeTab.objects
        engine.setDrawing(activeTab.drawing)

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

    var exportText: String {
        "\(activeDocument.title)\n\(activeDocument.courseName)\nP \(state.currentPage) / \(state.pageCount)"
    }

    private var activeIndex: Int {
        tabs.firstIndex { $0.id == activeTabID } ?? 0
    }

    func switchToTab(_ id: UUID) {
        guard id != activeTabID,
              let index = tabs.firstIndex(where: { $0.id == id })
        else { return }

        saveCurrent()
        activeTabID = id
        let tab = tabs[index]

        state.objects = tab.objects
        state.currentPage = tab.currentPage
        state.pageCount = tab.document.pageCount
        state.clearSelection()
        state.editingTextObjectID = nil
        state.isWriting = false
        state.expandedTool = nil

        engine.setDrawing(tab.drawing)
        updateHistoryFlags()
    }

    func commitSnapshot() {
        saveCurrent()
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }

        let snapshot = EditorSnapshot(
            drawing: copyDrawing(engine.currentDrawing),
            objects: state.objects
        )
        tabs[index].history.record(snapshot)
        updateHistoryFlags()
    }

    func undo() {
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }
        let current = EditorSnapshot(
            drawing: copyDrawing(engine.currentDrawing),
            objects: state.objects
        )
        guard let snapshot = tabs[index].history.undo(current: current) else { return }
        apply(snapshot, at: index)
    }

    func redo() {
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }
        let current = EditorSnapshot(
            drawing: copyDrawing(engine.currentDrawing),
            objects: state.objects
        )
        guard let snapshot = tabs[index].history.redo(current: current) else { return }
        apply(snapshot, at: index)
    }

    func closeTab(_ id: UUID) {
        guard tabs.count > 1,
              let index = tabs.firstIndex(where: { $0.id == id })
        else { return }

        let wasActive = id == activeTabID
        saveCurrent()
        tabs.remove(at: index)

        if wasActive {
            let nextIndex = min(index, tabs.count - 1)
            switchToTab(tabs[nextIndex].id)
        }
    }

    func renameActive(to title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let index = tabs.firstIndex(where: { $0.id == activeTabID })
        else { return }

        tabs[index].document.title = trimmed
    }

    func duplicateActiveTab() {
        saveCurrent()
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
        let copiedDrawing = copyDrawing(source.drawing)
        let copiedObjects = source.objects

        let newTab = WritingTab(
            document: duplicatedDocument,
            drawing: copiedDrawing,
            objects: copiedObjects,
            currentPage: source.currentPage
        )

        tabs.insert(newTab, at: sourceIndex + 1)
        activeTabID = newTab.id
        state.objects = newTab.objects
        state.currentPage = newTab.currentPage
        state.pageCount = newTab.document.pageCount
        state.clearSelection()
        engine.setDrawing(newTab.drawing)
        updateHistoryFlags()
    }

    func setPage(_ page: Int) {
        state.setPage(page)
        saveCurrent()
    }

    private func saveCurrent() {
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }
        tabs[index].drawing = copyDrawing(engine.currentDrawing)
        tabs[index].objects = state.objects
        tabs[index].currentPage = state.currentPage
    }

    private func apply(_ snapshot: EditorSnapshot, at index: Int) {
        let drawing = copyDrawing(snapshot.drawing)
        tabs[index].drawing = drawing
        tabs[index].objects = snapshot.objects
        state.objects = snapshot.objects
        state.clearSelection()
        state.editingTextObjectID = nil
        state.isWriting = false
        engine.setDrawing(drawing)
        updateHistoryFlags()
    }

    private func updateHistoryFlags() {
        let history = activeTab.history
        canUndo = history.canUndo
        canRedo = history.canRedo
    }

    private func copyDrawing(_ drawing: PKDrawing) -> PKDrawing {
        (try? PKDrawing(data: drawing.dataRepresentation())) ?? drawing
    }
}
