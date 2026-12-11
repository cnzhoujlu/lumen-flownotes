import SwiftUI

private struct LumenAccentEnvironmentKey: EnvironmentKey {
    static let defaultValue = Color(hex: PreferenceKeys.defaultAccentHex)
}

extension EnvironmentValues {
    var lumenAccent: Color {
        get { self[LumenAccentEnvironmentKey.self] }
        set { self[LumenAccentEnvironmentKey.self] = newValue }
    }
}

struct LumenPageBackgroundModifier: ViewModifier {
    @Environment(\.lumenAccent) private var accent

    func body(content: Content) -> some View {
        content.background {
            AppBackground(accent: accent)
        }
    }
}

extension View {
    func lumenPageBackground() -> some View {
        modifier(LumenPageBackgroundModifier())
    }
}
