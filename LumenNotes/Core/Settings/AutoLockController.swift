import UIKit

@MainActor
enum AutoLockController {
    static func apply(_ option: AutoLockOption) {
        // iPadOS does not expose an app-specific auto-lock duration API.
        // "Never" maps to the public idle-timer override; other values stay
        // under the system setting and are intentionally Mock UI choices.
        UIApplication.shared.isIdleTimerDisabled = option == .never
    }
}
