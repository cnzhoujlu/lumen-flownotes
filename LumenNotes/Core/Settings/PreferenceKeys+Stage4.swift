import Foundation

extension PreferenceKeys {
    // Account & sync
    static let syncOverWiFiOnly = "lumen.syncOverWiFiOnly"

    // Appearance
    static let appIcon = "lumen.appIcon"

    // General
    static let defaultLandingPage = "lumen.defaultLandingPage"
    static let autoLock = "lumen.autoLock"
    static let notificationsEnabled = "lumen.notificationsEnabled"
    static let lectureReminderEnabled = "lumen.lectureReminderEnabled"
    static let dailyReviewReminderEnabled = "lumen.dailyReviewReminderEnabled"
    static let hapticsEnabled = "lumen.hapticsEnabled"
    static let lastWorkspaceSection = "lumen.lastWorkspaceSection"

    // Writing & toolbar
    static let toolbarPosition = "lumen.toolbarPosition"
    static let toolbarMode = "lumen.toolbarMode"
    static let toolbarDraggable = "lumen.toolbarDraggable"
    static let toolbarFreeX = "lumen.toolbarFreeX"
    static let toolbarFreeY = "lumen.toolbarFreeY"
    static let doubleTapCanvasAction = "lumen.doubleTapCanvasAction"
    static let pencilDoubleTapAction = "lumen.pencilDoubleTapAction"
    static let palmRejectionEnabled = "lumen.palmRejectionEnabled"

    // ClassFlow
    static let classFlowMarkerShortcut = "lumen.classFlowMarkerShortcut"
    static let classFlowDefaultMarker = "lumen.classFlowDefaultMarker"
    static let classFlowHapticsEnabled = "lumen.classFlowHapticsEnabled"

    // Playback & review
    static let playbackPosition = "lumen.playbackPosition"
    static let pauseOnScrub = "lumen.pauseOnScrub"
    static let reviewInkHex = "lumen.reviewInkHex"
    static let reviewLayerDefaultVisible = "lumen.reviewLayerDefaultVisible"

    // Storage & advanced
    static let storageCacheCleared = "lumen.storageCacheCleared"
    static let lastCacheCleanDate = "lumen.lastCacheCleanDate"
    static let lastPDFOptimizeDate = "lumen.lastPDFOptimizeDate"

    // Defaults
    static let defaultSyncOverWiFiOnly = true
    static let defaultAppIcon = SettingsAppIcon.lumen.rawValue
    static let defaultLandingPageValue = DefaultLandingPage.home.rawValue
    static let defaultAutoLock = AutoLockOption.system.rawValue
    static let defaultNotificationsEnabled = true
    static let defaultHapticsEnabled = true
    static let defaultToolbarPosition = ToolbarPositionPreference.bottom.rawValue
    static let defaultToolbarMode = ToolbarModePreference.full.rawValue
    static let defaultToolbarDraggable = true
    static let defaultToolbarFreeX = 0.5
    static let defaultToolbarFreeY = 0.82
    static let defaultDoubleTapCanvasAction = DoubleTapCanvasAction.none.rawValue
    static let defaultPencilDoubleTapAction = PencilDoubleTapAction.none.rawValue
    static let defaultPalmRejectionEnabled = false
    static let defaultClassFlowMarkerShortcut = ClassFlowMarkerShortcut.pencilDoubleTap.rawValue
    static let defaultClassFlowDefaultMarker = ManualMarkerKind.focus.rawValue
    static let defaultClassFlowHapticsEnabled = true
    static let defaultPlaybackPosition = PlaybackControllerStyle.bottom.rawValue
    static let defaultPauseOnScrub = true
    static let defaultReviewInkHex = "#203A72"
    static let defaultReviewLayerVisible = true
    static let defaultStorageCacheCleared = false

    /// Removes every app preference owned by the settings screen while keeping
    /// mock/business data in memory.
    static func resetAllSettings() {
        let defaults = UserDefaults.standard
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix("lumen.") {
            defaults.removeObject(forKey: key)
        }
    }
}
