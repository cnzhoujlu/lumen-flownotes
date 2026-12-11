import UIKit

@MainActor
enum LumenHaptics {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        guard isEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    static func classFlowImpact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        guard isEnabled, isClassFlowEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    static func selection() {
        guard isEnabled else { return }
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }

    private static var isEnabled: Bool {
        UserDefaults.standard.object(forKey: PreferenceKeys.hapticsEnabled) as? Bool
            ?? PreferenceKeys.defaultHapticsEnabled
    }

    private static var isClassFlowEnabled: Bool {
        UserDefaults.standard.object(forKey: PreferenceKeys.classFlowHapticsEnabled) as? Bool
            ?? PreferenceKeys.defaultClassFlowHapticsEnabled
    }
}
