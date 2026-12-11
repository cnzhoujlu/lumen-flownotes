import SwiftUI
import UIKit

struct ClassFlowReviewView: View {
    let session: ClassFlowSession
    let onClose: () -> Void
    let onContinue: (TimelineEvent) -> Void

    @EnvironmentObject private var sessionState: SessionState

    @State private var selectedEventID: TimelineEvent.ID?
    @State private var scrollTarget: TimelineEvent.ID?
    @State private var isPlaybackPresented = false

    private var selectedEvent: TimelineEvent? {
        guard let selectedEventID else { return session.events.first }
        return session.event(withID: selectedEventID) ?? session.events.first
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar

            GeometryReader { proxy in
                if proxy.size.width < 760 {
                    compactLayout
                } else {
                    regularLayout
                }
            }
        }
        .background(Color(uiColor: .systemBackground))
        .overlay {
            if sessionState.isLayerPanelPresented {
                layerPanelOverlay
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            if selectedEventID == nil {
                selectedEventID = session.events.first?.id
            }
        }
        .fullScreenCover(
            isPresented: $isPlaybackPresented,
            onDismiss: { sessionState.closePlayback() }
        ) {
            ClassFlowPlaybackView(
                session: session,
                onClose: { isPlaybackPresented = false }
            )
        }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Button(action: onClose) {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("返回")

            VStack(alignment: .leading, spacing: 2) {
                Text(session.courseName)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)

                Text("\(session.title) · \(session.durationText)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Button {
                sessionState.isLayerPanelPresented = false
                sessionState.startPlayback(session)
                isPlaybackPresented = true
            } label: {
                Label("Playback", systemImage: "play.rectangle.fill")
                    .labelStyle(.titleAndIcon)
                    .font(.subheadline.weight(.medium))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)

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

    private var regularLayout: some View {
        HStack(spacing: 0) {
            timelinePane
                .frame(width: 340)
                .background(Color(uiColor: .systemGroupedBackground))

            Divider()

            canvasPane
        }
    }

    private var compactLayout: some View {
        VStack(spacing: 0) {
            ClassFlowTimelineList(
                events: session.events,
                selectedEventID: $selectedEventID,
                scrollTarget: $scrollTarget
            )
            .frame(height: 260)
            .background(Color(uiColor: .systemGroupedBackground))

            Divider()

            canvasPane
        }
    }

    private var timelinePane: some View {
        ClassFlowTimelineList(
            events: session.events,
            selectedEventID: $selectedEventID,
            scrollTarget: $scrollTarget
        )
    }

    private var canvasPane: some View {
        ZStack(alignment: .topTrailing) {
            Color(uiColor: .systemGroupedBackground)

            GeometryReader { proxy in
                let page = selectedEvent?.page ?? session.pageRange.lowerBound
                let content = ClassFlowMockData.pageContent(for: session, page: page)
                let size = fittedPageSize(
                    in: CGSize(
                        width: max(1, proxy.size.width - 36),
                        height: max(1, proxy.size.height - 36)
                    )
                )

                ReviewPaperPage(
                    session: session,
                    content: content,
                    selectedEvent: selectedEvent,
                    visibility: sessionState.layerVisibility,
                    store: sessionState.reviewInkStore,
                    showsSnapshot: true,
                    showsAnchors: true,
                    onAnchorTap: { anchor in
                        selectedEventID = anchor.eventID
                        scrollTarget = anchor.eventID
                    }
                )
                .frame(width: size.width, height: size.height)
                .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            }

            continueButton
        }
    }

    private var continueButton: some View {
        Button {
            guard let event = selectedEvent ?? session.events.first else { return }
            onContinue(event)
        } label: {
            Label("在此处继续", systemImage: "arrow.right.to.line")
                .font(.subheadline.weight(.medium))
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.regular)
        .padding(14)
        .disabled(selectedEvent == nil)
    }

    private var layerPanelOverlay: some View {
        ZStack(alignment: .topTrailing) {
            Color.clear
                .contentShape(Rectangle())
                .ignoresSafeArea()
                .onTapGesture {
                    sessionState.isLayerPanelPresented = false
                }

            ClassFlowLayerPanel(mode: .review)
                .padding(.top, 64)
                .padding(.trailing, 14)
        }
    }
}

struct ClassFlowArchiveReviewView: View {
    let session: ClassFlowSession

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var writingRouter: WritingRouter
    @EnvironmentObject private var sessionState: SessionState
    @AppStorage(PreferenceKeys.reviewLayerDefaultVisible)
    private var reviewLayerDefaultVisible = PreferenceKeys.defaultReviewLayerVisible
    @State private var didApplyDefaultLayer = false

    var body: some View {
        ClassFlowReviewView(
            session: session,
            onClose: { dismiss() },
            onContinue: { event in
                writingRouter.open(
                    document: session.writingDocument,
                    page: event.page
                )
            }
        )
        .onAppear {
            guard !didApplyDefaultLayer else { return }
            didApplyDefaultLayer = true
            sessionState.layerVisibility.reviewInk = reviewLayerDefaultVisible
        }
    }
}
