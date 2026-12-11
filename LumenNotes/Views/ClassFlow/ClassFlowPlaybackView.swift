import SwiftUI
import UIKit

struct ClassFlowPlaybackView: View {
    let session: ClassFlowSession
    let onClose: () -> Void

    @EnvironmentObject private var sessionState: SessionState
    @Environment(\.displayScale) private var displayScale
    @AppStorage(PreferenceKeys.playbackPosition)
    private var playbackPositionRaw = PreferenceKeys.defaultPlaybackPosition

    private var playbackPosition: PlaybackControllerStyle {
        PlaybackControllerStyle(rawValue: playbackPositionRaw) ?? .bottom
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar

            GeometryReader { proxy in
                ZStack {
                    Color(uiColor: .systemGroupedBackground)

                    PlaybackCanvasStage(
                        session: session,
                        page: sessionState.playback.currentPage,
                        event: sessionState.currentPlaybackEvent(),
                        visibility: sessionState.layerVisibility,
                        store: sessionState.reviewInkStore,
                        scale: displayScale,
                        tool: sessionState.reviewTool,
                        onBeginWriting: {
                            sessionState.pausePlaybackForInk()
                        }
                    )

                    PlaybackInkToolbar()
                        .padding(.horizontal, 12)
                        .padding(.bottom, proxy.safeAreaInsets.bottom + 8)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)

                    PlaybackPlayerHost(
                        session: session,
                        safeArea: proxy.safeAreaInsets,
                        onClose: onClose
                    )

                    if sessionState.isLayerPanelPresented {
                        layerPanelOverlay
                    }
                }
            }
        }
        .background(Color(uiColor: .systemBackground))
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if !sessionState.playback.isActive
                || sessionState.playback.sessionID != session.id {
                sessionState.startPlayback(session)
            }
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 100_000_000)
                guard !Task.isCancelled else { break }
                await MainActor.run {
                    sessionState.advancePlayback(by: 0.1)
                }
            }
        }
        .onDisappear {
            sessionState.isLayerPanelPresented = false
        }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                sessionState.isLayerPanelPresented = false
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("关闭回放")

            VStack(alignment: .leading, spacing: 2) {
                Text(session.courseName)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)

                Text("\(session.title) · \(session.durationText)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            PlaybackSessionTabs(session: session)
                .padding(.leading, 6)

            Spacer(minLength: 8)

            if playbackPosition == .top {
                PlaybackTopControls(session: session)
            }

            Menu {
                Button {
                    sessionState.isLayerPanelPresented = true
                } label: {
                    Label("图层管理", systemImage: "square.3.layers.3d")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("更多")
        }
        .padding(.horizontal, 10)
        .frame(height: 54)
        .background {
            Color(uiColor: .secondarySystemGroupedBackground)
                .ignoresSafeArea(edges: .top)
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color(uiColor: .separator).opacity(0.5))
                .frame(height: 0.5)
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

            ClassFlowLayerPanel(mode: .playback)
                .padding(.top, 64)
                .padding(.trailing, 14)
        }
    }
}

private struct PlaybackSessionTabs: View {
    let session: ClassFlowSession

    var body: some View {
        HStack(spacing: 6) {
            tab("PDF P\(session.pageRange.lowerBound)-P\(session.pageRange.upperBound)")
            tab("笔记 P6")
        }
    }

    private func tab(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(session.color)
            .lineLimit(1)
            .padding(.horizontal, 8)
            .frame(height: 24)
            .background {
                Capsule()
                    .fill(session.color.opacity(0.10))
            }
            .overlay {
                Capsule()
                    .strokeBorder(session.color.opacity(0.20), lineWidth: 1)
            }
    }
}

private struct PlaybackCanvasStage: View {
    let session: ClassFlowSession
    let page: Int
    let event: TimelineEvent?
    let visibility: ReviewLayerVisibility
    @ObservedObject var store: ReviewInkStore
    let scale: CGFloat
    let tool: ReviewInkTool
    let onBeginWriting: () -> Void

    private var safePage: Int {
        min(max(page, session.pageRange.lowerBound), session.pageRange.upperBound)
    }

    private var content: ClassFlowPageContent {
        ClassFlowMockData.pageContent(for: session, page: safePage)
    }

    var body: some View {
        GeometryReader { proxy in
            let size = fittedPageSize(
                in: CGSize(
                    width: max(1, proxy.size.width - 24),
                    height: max(1, proxy.size.height - 24)
                )
            )

            ZStack {
                ReviewPaperPage(
                    session: session,
                    content: content,
                    selectedEvent: event,
                    visibility: visibility,
                    store: store,
                    showsSnapshot: false,
                    showsAnchors: false,
                    onAnchorTap: nil
                )
                .frame(width: size.width, height: size.height)

                ReviewInkCanvas(
                    store: store,
                    documentID: session.documentID,
                    page: safePage,
                    pageSize: size,
                    scale: scale,
                    tool: tool,
                    isWritable: visibility.reviewInk,
                    onBegin: onBeginWriting
                )
                .frame(width: size.width, height: size.height)
                .opacity(visibility.reviewInk ? 1 : 0)
                .allowsHitTesting(visibility.reviewInk)
            }
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
    }
}
