import Combine
import Foundation

@MainActor
final class SessionState: ObservableObject {
    // Lifecycle
    @Published private(set) var phase: SessionPhase = .idle
    @Published private(set) var activeSession: ClassFlowSession?
    @Published private(set) var reviewSession: ClassFlowSession?
    @Published private(set) var archivedSessions: [ClassFlowSession] = ClassFlowMockData.archivedSessions
    @Published private(set) var manualMarkers: [TimelineEvent] = []

    // Active popover / sheets / panels
    @Published var isActivePopoverPresented = false
    @Published var isEndSheetPresented = false
    @Published var isLayerPanelPresented = false

    // Runtime review/playback presentation state. Persisted preferences live in
    // @AppStorage inside the Settings and Playback views.
    @Published var layerVisibility = ReviewLayerVisibility()
    @Published var reviewTool: ReviewInkTool = .pen

    // Playback
    @Published var playback = PlaybackProgress()

    let reviewInkStore = ReviewInkStore()

    private var accumulatedElapsed: TimeInterval = 45 * 60 + 12
    private var runningSince: Date?
    private var playbackSession: ClassFlowSession?

    // MARK: - Derived state

    var endSummary: ClassFlowEndSummary {
        activeSession?.endSummary ?? ClassFlowMockData.defaultEndSummary
    }

    var activeElapsed: TimeInterval {
        elapsed(at: .now)
    }

    var activeElapsedText: String {
        elapsedText(at: .now)
    }

    var isLiveSession: Bool {
        phase == .active || phase == .paused
    }

    func elapsed(at date: Date = .now) -> TimeInterval {
        guard let runningSince else { return accumulatedElapsed }
        return accumulatedElapsed + max(0, date.timeIntervalSince(runningSince))
    }

    func elapsedText(at date: Date = .now) -> String {
        let total = max(0, Int(elapsed(at: date)))
        let hours = total / 3_600
        let minutes = (total % 3_600) / 60
        let seconds = total % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    func markerCount(for kind: ManualMarkerKind) -> Int {
        manualMarkers.filter { marker in
            marker.symbol == kind.symbol
        }.count
    }

    // MARK: - Session lifecycle

    func startSession(_ session: ClassFlowSession) {
        activeSession = session
        reviewSession = nil
        manualMarkers = []
        accumulatedElapsed = 45 * 60 + 12
        runningSince = .now
        phase = .active

        isActivePopoverPresented = false
        isEndSheetPresented = false
        isLayerPanelPresented = false
        playback = PlaybackProgress()
        playbackSession = nil
        layerVisibility = ReviewLayerVisibility()
    }

    func pause() {
        guard phase == .active else { return }
        accumulatedElapsed = elapsed(at: .now)
        runningSince = nil
        phase = .paused
    }

    func resume() {
        guard activeSession != nil, phase == .paused else { return }
        runningSince = .now
        phase = .active
    }

    func togglePause() {
        if phase == .active {
            pause()
        } else if phase == .paused {
            resume()
        }
    }

    func requestEnd() {
        guard activeSession != nil else { return }
        if phase == .active {
            pause()
        }
        isActivePopoverPresented = false
        isEndSheetPresented = true
    }

    func continueActive() {
        guard activeSession != nil else { return }
        isEndSheetPresented = false
        runningSince = .now
        phase = .active
    }

    func finishSession() {
        guard let activeSession else { return }
        let completed = ClassFlowMockData.completedSession(
            from: activeSession,
            markers: manualMarkers
        )

        isEndSheetPresented = false
        isActivePopoverPresented = false
        isLayerPanelPresented = false
        runningSince = nil
        reviewSession = completed
        self.activeSession = nil
        phase = .review

        if !archivedSessions.contains(where: { $0.id == completed.id }) {
            archivedSessions.insert(completed, at: 0)
        }
    }

    func finishAndClose() {
        finishSession()
        phase = .idle
        activeSession = nil
        reviewSession = nil
        playback = PlaybackProgress()
        playbackSession = nil
    }

    func closeReview() {
        phase = .idle
        activeSession = nil
        reviewSession = nil
        isLayerPanelPresented = false
        layerVisibility.classroomInk = true
        layerVisibility.highlights = true
        playback = PlaybackProgress()
        playbackSession = nil
    }

    func continueFromReview() {
        phase = .idle
        activeSession = nil
        reviewSession = nil
        isLayerPanelPresented = false
        layerVisibility.classroomInk = true
        layerVisibility.highlights = true
        playback = PlaybackProgress()
        playbackSession = nil
    }

    // MARK: - Manual markers

    func mark(_ kind: ManualMarkerKind) {
        guard let activeSession else { return }
        let total = elapsed(at: .now)
        let progress = min(max(total / (Double(activeSession.durationMinutes) * 60), 0), 1)
        let page = activeSession.page(for: progress)
        let event = TimelineEvent(
            id: "manual-\(UUID().uuidString)",
            timeText: clockText(for: total),
            progress: progress,
            page: page,
            kind: .marker,
            title: kind.title,
            detail: "人工标记 · \(kind.title)",
            symbol: kind.symbol,
            colorHex: kind.colorHex,
            focus: nil,
            anchorIDs: []
        )
        manualMarkers.append(event)
    }

    func clockText(for elapsed: TimeInterval) -> String {
        let total = max(0, Int(elapsed))
        let hour = 9 + total / 3_600
        let minute = (total % 3_600) / 60
        return String(format: "%02d:%02d", hour, minute)
    }

    // MARK: - Playback

    func startPlayback(_ session: ClassFlowSession) {
        playbackSession = session
        playback = PlaybackProgress(
            isActive: true,
            isPlaying: true,
            progress: 0,
            speed: 1,
            currentPage: session.pageRange.lowerBound,
            sessionID: session.id,
            duration: 120
        )
        reviewTool = .pen
    }

    func togglePlayback() {
        guard playback.isActive else { return }
        if playback.isPlaying {
            playback.isPlaying = false
        } else {
            if playback.progress >= 0.999 {
                playback.progress = 0
                playback.currentPage = playbackSession?.pageRange.lowerBound
                    ?? playback.currentPage
            }
            playback.isPlaying = true
        }
    }

    func pausePlaybackForInk() {
        guard playback.isPlaying else { return }
        playback.isPlaying = false
    }

    func scrubPlayback(to progress: Double) {
        guard playback.isActive, let playbackSession else { return }
        let clamped = min(max(progress, 0), 1)
        playback.progress = clamped
        playback.currentPage = playbackSession.page(for: clamped)
        if clamped >= 1 {
            playback.isPlaying = false
        }
    }

    func setPlaybackSpeed(_ speed: Double) {
        playback.speed = speed
    }

    func advancePlayback(by interval: TimeInterval) {
        guard playback.isActive,
              playback.isPlaying,
              let playbackSession,
              playback.duration > 0
        else { return }

        let delta = (interval / playback.duration) * playback.speed
        let next = min(playback.progress + delta, 1)
        playback.progress = next
        playback.currentPage = playbackSession.page(for: next)

        if next >= 1 {
            playback.isPlaying = false
        }
    }

    func closePlayback() {
        playback.isActive = false
        playback.isPlaying = false
        playbackSession = nil
    }

    func currentPlaybackEvent() -> TimelineEvent? {
        guard let playbackSession else { return nil }
        return playbackSession.event(at: playback.progress)
    }

    func playbackTimeText() -> String {
        guard let playbackSession else { return "09:00" }
        return playbackSession.timeText(for: playback.progress)
    }

    func playbackTotalTimeText() -> String {
        playbackSession?.timeText(for: 1) ?? "10:35"
    }
}
