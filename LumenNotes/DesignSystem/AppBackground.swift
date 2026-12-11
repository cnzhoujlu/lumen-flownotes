import SwiftUI
import UIKit

struct AppBackground: View {
    let accent: Color

    @Environment(\.materialStyle) private var materialStyle
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)

            if materialStyle == .glass && !reduceTransparency {
                RadialGradient(
                    colors: [
                        accent.opacity(colorScheme == .dark ? 0.20 : 0.14),
                        accent.opacity(0.03),
                        .clear
                    ],
                    center: .topLeading,
                    startRadius: 40,
                    endRadius: 680
                )

                RadialGradient(
                    colors: [
                        accent.opacity(colorScheme == .dark ? 0.12 : 0.08),
                        .clear
                    ],
                    center: .bottomTrailing,
                    startRadius: 20,
                    endRadius: 620
                )
            }
        }
        .ignoresSafeArea()
    }
}
