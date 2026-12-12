import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers

private enum WritingPresentation {
    case writing
    case review
}

struct WritingView: View {
    @StateObject private var workspace: WritingWorkspace
    let isWindowScene: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dismissWindow) private var dismissWindow
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject private var sessionState: SessionState

    @AppStorage(PreferenceKeys.toolbarPosition)
    private var toolbarPositionRaw = PreferenceKeys.defaultToolbarPosition
    @AppStorage(PreferenceKeys.reviewLayerDefaultVisible)
    private var reviewLayerDefaultVisible = PreferenceKeys.defaultReviewLayerVisible
    @AppStorage(PreferenceKeys.doubleTapCanvasAction)
    private var doubleTapCanvasActionRaw = PreferenceKeys.defaultDoubleTapCanvasAction
    @AppStorage(PreferenceKeys.pencilDoubleTapAction)
    private var pencilDoubleTapActionRaw = PreferenceKeys.defaultPencilDoubleTapAction
    @AppStorage(PreferenceKeys.classFlowMarkerShortcut)
    private var classFlowMarkerShortcutRaw = PreferenceKeys.defaultClassFlowMarkerShortcut
    @AppStorage(PreferenceKeys.classFlowDefaultMarker)
    private var classFlowDefaultMarkerRaw = PreferenceKeys.defaultClassFlowDefaultMarker
    @AppStorage(PreferenceKeys.palmRejectionEnabled)
    private var palmRejectionEnabled = PreferenceKeys.defaultPalmRejectionEnabled

    @State private var presentation: WritingPresentation = .writing
    @State private var isAssetLibraryPresented = false
    @State private var isSidebarPresented = false
    @State private var isPaperPickerPresented = false
    @State private var isTimerPresented = false
    @State private var isPhotoPickerPresented = false
    @State private var isFileImporterPresented = false
    @State private var isQuickLookPresented = false
    @State private var quickLookURL: URL?
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var canvasSize: CGSize = .zero
    @State private var alertMessage: String?
    @StateObject private var canvasViewport = CanvasViewport()
    @StateObject private var timerController = WritingTimerController()

    init(
        documents: [WritingDocument],
        preferredDocumentID: String? = nil,
        preferredPage: Int? = nil,
        isWindowScene: Bool = false
    ) {
        _workspace = StateObject(
            wrappedValue: WritingWorkspace(
                documents: documents,
                preferredDocumentID: preferredDocumentID,
                initialPage: preferredPage
            )
        )
        self.isWindowScene = isWindowScene
    }

    var body: some View {
        Group {
            switch presentation {
            case .writing:
                writingContent
            case .review:
                reviewContent
            }
        }
        .sheet(isPresented: $isPaperPickerPresented) {
            PaperStylePicker(
                state: workspace.state,
                onSelect: { workspace.setPaperStyle($0) }
            )
        }
        .sheet(isPresented: $isQuickLookPresented) {
            if let quickLookURL {
                VStack(spacing: 0) {
                    QuickLookPreview(url: quickLookURL)

                    Text("PPT 为只读预览；导出 PDF 后可在画布上书写。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(Color(uiColor: .secondarySystemGroupedBackground))
                }
                .ignoresSafeArea(edges: .bottom)
            }
        }
        .sheet(isPresented: $sessionState.isEndSheetPresented) {
            ClassFlowEndSheet(
                summary: sessionState.endSummary,
                onReview: {
                    sessionState.finishSession()
                    presentation = .review
                },
                onContinue: {
                    sessionState.continueActive()
                },
                onDone: {
                    sessionState.finishAndClose()
                    closeWriting()
                }
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .interactiveDismissDisabled()
        }
        .onAppear {
            applyWritingPreferences()
        }
        .onChange(of: toolbarPositionRaw) { _, _ in
            applyToolbarPosition()
        }
        .onChange(of: reviewLayerDefaultVisible) { _, newValue in
            sessionState.layerVisibility.reviewInk = newValue
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                workspace.flushPersistence()
            }
        }
        .onDisappear {
            timerController.pause()
            workspace.flushPersistence()
            sessionState.isActivePopoverPresented = false
            sessionState.isLayerPanelPresented = false
            if sessionState.phase == .active {
                sessionState.pause()
            }
        }
    }

    private var toolbarPosition: ToolbarPositionPreference {
        ToolbarPositionPreference(rawValue: toolbarPositionRaw) ?? .bottom
    }

    private var doubleTapCanvasAction: DoubleTapCanvasAction {
        DoubleTapCanvasAction(rawValue: doubleTapCanvasActionRaw) ?? .none
    }

    private var pencilDoubleTapAction: PencilDoubleTapAction {
        PencilDoubleTapAction(rawValue: pencilDoubleTapActionRaw) ?? .none
    }

    private var classFlowMarkerShortcut: ClassFlowMarkerShortcut {
        ClassFlowMarkerShortcut(rawValue: classFlowMarkerShortcutRaw) ?? .pencilDoubleTap
    }

    private var classFlowDefaultMarker: ManualMarkerKind {
        ManualMarkerKind(rawValue: classFlowDefaultMarkerRaw) ?? .focus
    }

    private func applyWritingPreferences() {
        applyToolbarPosition()
        sessionState.layerVisibility.reviewInk = reviewLayerDefaultVisible
    }

    private func applyToolbarPosition() {
        switch toolbarPosition {
        case .bottom:
            workspace.state.toolbarEdge = .bottom
            workspace.state.toolbarFraction = 0.5
        case .side:
            workspace.state.toolbarEdge = .right
            workspace.state.toolbarFraction = 0.5
        case .free:
            break
        }
    }

    private func handleCanvasDoubleTap() {
        if sessionState.isLiveSession, classFlowMarkerShortcut == .canvasDoubleTap {
            applyClassFlowDefaultMarker()
            return
        }

        switch doubleTapCanvasAction {
        case .none:
            break
        case .markerMenu:
            openMarkerMenu()
        case .undo:
            workspace.undo()
            LumenHaptics.impact(.light)
        }
    }

    private func handlePencilDoubleTap() {
        if sessionState.isLiveSession, classFlowMarkerShortcut == .pencilDoubleTap {
            applyClassFlowDefaultMarker()
            return
        }

        switch pencilDoubleTapAction {
        case .none:
            break
        case .toggleEraser:
            if workspace.state.activeTool == .eraser {
                workspace.state.selectTool(.pen)
            } else {
                workspace.state.selectTool(.eraser)
            }
            LumenHaptics.impact(.light)
        case .markFocus:
            if sessionState.isLiveSession {
                sessionState.mark(.focus)
                LumenHaptics.classFlowImpact()
            }
        case .markerMenu:
            openMarkerMenu()
        }
    }

    private func handleEdgeSwipe() {
        guard sessionState.isLiveSession,
              classFlowMarkerShortcut == .screenEdgeSwipe
        else { return }

        openMarkerMenu()
    }

    private func applyClassFlowDefaultMarker() {
        guard sessionState.isLiveSession else { return }
        sessionState.mark(classFlowDefaultMarker)
        LumenHaptics.classFlowImpact()
    }

    private func openMarkerMenu() {
        guard sessionState.isLiveSession else {
            alertMessage = "当前没有正在进行的 ClassFlow。"
            return
        }

        sessionState.isLayerPanelPresented = false
        sessionState.isActivePopoverPresented = true
        LumenHaptics.classFlowImpact()
    }

    private var writingContent: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 0) {
                WritingTopBar(
                    workspace: workspace,
                    state: workspace.state,
                    onBack: closeWriting,
                    onOpenSidebar: {
                        withAnimation(.easeOut(duration: 0.20)) {
                            isSidebarPresented.toggle()
                        }
                    }
                )

                GeometryReader { proxy in
                    ZStack(alignment: .topLeading) {
                        workspace.state.paperStyle.background

                        if let pdfData = workspace.activeTab.backgroundPDFData {
                            PDFPageBackgroundView(
                                data: pdfData,
                                page: workspace.state.currentPage
                            )
                            .scaleEffect(canvasViewport.scale, anchor: .topLeading)
                            .offset(canvasViewport.offset)
                        } else {
                            PaperBackgroundView(style: workspace.state.paperStyle)
                                .scaleEffect(canvasViewport.scale, anchor: .topLeading)
                                .offset(canvasViewport.offset)
                        }

                        MockPaperCanvas(
                            state: workspace.state,
                            engine: workspace.engine,
                            viewport: canvasViewport,
                            palmRejectionEnabled: palmRejectionEnabled,
                            onDoubleTap: handleCanvasDoubleTap,
                            onPencilDoubleTap: handlePencilDoubleTap,
                            onEdgeSwipe: handleEdgeSwipe
                        )

                        WritingReviewInkLayer(
                            state: workspace.state,
                            store: sessionState.reviewInkStore,
                            documentID: workspace.activeDocument.id,
                            visible: sessionState.layerVisibility.reviewInk,
                            viewport: canvasViewport
                        )

                        CanvasObjectLayer(
                            state: workspace.state,
                            workspace: workspace,
                            canvasSize: proxy.size,
                            accent: workspace.activeDocument.color,
                            viewport: canvasViewport
                        )

                        ContextStyleBar(
                            state: workspace.state,
                            canvasSize: proxy.size
                        )
                        .opacity(canvasViewport.isTransformed ? 0 : 1)
                        .allowsHitTesting(!canvasViewport.isTransformed)

                        FloatingToolbar(
                            state: workspace.state,
                            accent: workspace.activeDocument.color,
                            canvasSize: proxy.size,
                            safeArea: proxy.safeAreaInsets,
                            onOpenAssets: {
                                isAssetLibraryPresented = true
                            },
                            onMoreTool: { tool in
                                handleMoreTool(tool, canvasSize: proxy.size)
                            }
                        )

                        if isAssetLibraryPresented {
                            assetLibraryOverlay(size: proxy.size)
                        }

                        WritingPageBadge(state: workspace.state)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 6)
                            .background(Color.primary.opacity(0.05), in: Capsule())
                            .overlay {
                                Capsule()
                                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
                            }
                            .padding(.trailing, 14)
                            .padding(.bottom, 14)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                            .allowsHitTesting(false)

                        if isTimerPresented {
                            WritingTimerOverlay(
                                controller: timerController,
                                onClose: {
                                    timerController.pause()
                                    isTimerPresented = false
                                }
                            )
                            .padding(.top, 12)
                            .padding(.trailing, 14)
                            .frame(
                                maxWidth: .infinity,
                                maxHeight: .infinity,
                                alignment: .topTrailing
                            )
                            .zIndex(15)
                        }

                        if isSidebarPresented {
                            WritingSidebarView(
                                workspace: workspace,
                                state: workspace.state,
                                onClose: {
                                    withAnimation(.easeOut(duration: 0.18)) {
                                        isSidebarPresented = false
                                    }
                                }
                            )
                            .padding(.top, 12)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .transition(.move(edge: .leading).combined(with: .opacity))
                            .zIndex(20)
                        }
                    }
                    .coordinateSpace(name: "writingSpace")
                    .onAppear {
                        canvasSize = proxy.size
                    }
                    .onChange(of: proxy.size) { _, newSize in
                        canvasSize = newSize
                    }
                    .dropDestination(for: AssetItem.self) { items, location in
                        guard let item = items.first else { return false }
                        workspace.state.addAsset(item, at: location)
                        workspace.state.selectTool(.image)
                        isAssetLibraryPresented = false
                        workspace.commitSnapshot()
                        return true
                    }
                    .photosPicker(
                        isPresented: $isPhotoPickerPresented,
                        selection: $selectedPhoto,
                        matching: .images
                    )
                    .fileImporter(
                        isPresented: $isFileImporterPresented,
                        allowedContentTypes: [
                            .pdf,
                            .image,
                            UTType(importedAs: "org.openxmlformats.presentationml.presentation"),
                            UTType(importedAs: "com.microsoft.powerpoint.ppt")
                        ],
                        allowsMultipleSelection: false
                    ) { result in
                        guard case .success(let urls) = result,
                              let url = urls.first
                        else { return }

                        let access = url.startAccessingSecurityScopedResource()
                        defer {
                            if access { url.stopAccessingSecurityScopedResource() }
                        }

                        let fileExtension = url.pathExtension.lowercased()
                        if fileExtension == "pdf" {
                            guard let data = try? Data(contentsOf: url),
                                  workspace.importPDF(
                                    data: data,
                                    title: url.deletingPathExtension().lastPathComponent
                                  )
                            else { return }
                            return
                        }

                        if ["png", "jpg", "jpeg", "heic", "heif", "gif", "webp", "tiff"].contains(fileExtension) {
                            guard let data = try? Data(contentsOf: url),
                                  let image = UIImage(data: data)
                            else { return }
                            let point = CGPoint(
                                x: max(180, canvasSize.width / 2),
                                y: max(140, canvasSize.height / 2)
                            )
                            workspace.state.addImage(image, at: point)
                            workspace.commitSnapshot()
                            workspace.updateActiveSource(
                                name: url.lastPathComponent,
                                size: data.count
                            )
                            return
                        }

                        guard let destination = QuickLookFileStore.copyForPreview(url) else {
                            return
                        }
                        quickLookURL = destination
                        isQuickLookPresented = true
                    }
                    .onChange(of: selectedPhoto?.itemIdentifier) { _, _ in
                        guard let item = selectedPhoto else { return }
                        Task {
                            guard let data = try? await item.loadTransferable(type: Data.self),
                                  let image = UIImage(data: data)
                            else { return }

                            await MainActor.run {
                                let point = CGPoint(
                                    x: max(180, canvasSize.width / 2),
                                    y: max(140, canvasSize.height / 2)
                                )
                                workspace.state.addImage(image, at: point)
                                workspace.commitSnapshot()
                                workspace.updateActiveSource(
                                    name: "相册照片",
                                    size: data.count
                                )
                                selectedPhoto = nil
                            }
                        }
                    }
                }
            }
            .background(Color.white)
            .ignoresSafeArea(edges: .bottom)

            if sessionState.isActivePopoverPresented {
                activePopoverOverlay
            }

            if sessionState.isLayerPanelPresented {
                layerPanelOverlay
            }
        }
        .onChange(of: workspace.activeTabID) { _, _ in
            isAssetLibraryPresented = false
            sessionState.isLayerPanelPresented = false
            canvasViewport.reset()
            workspace.engine.resetViewport()
            if workspace.state.activeTool == .assets {
                workspace.state.selectTool(.pen)
            }
        }
        .onChange(of: workspace.state.currentPage) { _, _ in
            canvasViewport.reset()
            workspace.engine.resetViewport()
        }
        .alert(
            "提示",
            isPresented: Binding(
                get: { alertMessage != nil },
                set: { presented in
                    if !presented {
                        alertMessage = nil
                    }
                }
            )
        ) {
            Button("好", role: .cancel) {
                alertMessage = nil
            }
        } message: {
            Text(alertMessage ?? "")
        }
    }

    @ViewBuilder
    private var reviewContent: some View {
        if let reviewSession = sessionState.reviewSession {
            ClassFlowReviewView(
                session: reviewSession,
                onClose: {
                    sessionState.closeReview()
                    presentation = .writing
                },
                onContinue: { event in
                    workspace.setPage(event.page)
                    sessionState.continueFromReview()
                    presentation = .writing
                }
            )
        } else {
            writingContent
        }
    }

    private var activePopoverOverlay: some View {
        ZStack(alignment: .topTrailing) {
            Color.clear
                .contentShape(Rectangle())
                .ignoresSafeArea()
                .onTapGesture {
                    sessionState.isActivePopoverPresented = false
                }

            ClassFlowActivePopover()
                .padding(.top, 64)
                .padding(.trailing, 14)
        }
    }

    private var layerPanelOverlay: some View {
        ZStack(alignment: .topTrailing) {
            Color.clear
                .contentShape(Rectangle())
                .ignoresSafeArea()
                .onTapGesture {
                    sessionState.isLayerPanelPresented = false
                }

            ClassFlowLayerPanel(mode: .writing)
                .padding(.top, 64)
                .padding(.trailing, 14)
        }
    }

    private func closeWriting() {
        if isWindowScene {
            dismissWindow()
        } else {
            dismiss()
        }
    }

    private func assetLibraryOverlay(size: CGSize) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)

            AssetLibraryPanel(
                onInsert: { item in
                    workspace.state.addAsset(
                        item,
                        at: CGPoint(x: size.width / 2, y: size.height / 2)
                    )
                    workspace.state.selectTool(.image)
                    isAssetLibraryPresented = false
                    workspace.commitSnapshot()
                },
                onClose: {
                    isAssetLibraryPresented = false
                    workspace.state.selectTool(.pen)
                }
            )
            .frame(height: min(520, max(280, size.height * 0.55)))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.14), lineWidth: 1)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
        .background(Color.clear)
    }

    private func handleMoreTool(_ tool: MoreTool, canvasSize: CGSize) {
        switch tool {
        case .laser:
            workspace.state.isLaserActive.toggle()
        case .stickyNote:
            workspace.state.addStickyNote(
                at: CGPoint(
                    x: max(180, canvasSize.width / 2),
                    y: max(140, canvasSize.height * 0.35)
                )
            )
            workspace.state.selectTool(.text)
            workspace.commitSnapshot()
        case .photo:
            isPhotoPickerPresented = true
        case .file:
            isFileImporterPresented = true
        case .background:
            isPaperPickerPresented = true
        case .timer:
            isTimerPresented.toggle()
            if !isTimerPresented {
                timerController.pause()
            }
        }
    }
}

private struct WritingReviewInkLayer: View {
    @ObservedObject var state: DrawingState
    @ObservedObject var store: ReviewInkStore
    let documentID: String
    let visible: Bool
    @ObservedObject var viewport: CanvasViewport

    var body: some View {
        ReviewInkSnapshotOverlay(
            store: store,
            documentID: documentID,
            page: state.currentPage,
            visible: visible
        )
        .scaleEffect(viewport.scale, anchor: .topLeading)
        .offset(viewport.offset)
        .allowsHitTesting(false)
    }
}
