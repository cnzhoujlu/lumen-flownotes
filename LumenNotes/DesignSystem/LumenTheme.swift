import SwiftUI

enum LumenTheme {
    // Layout
    static let pagePadding: CGFloat = 20
    static let pageSpacing: CGFloat = 24
    static let sectionSpacing: CGFloat = 20
    static let cardPadding: CGFloat = 16
    static let cardRadius: CGFloat = 20
    static let smallRadius: CGFloat = 16
    static let compactSpacing: CGFloat = 8
    static let mediumSpacing: CGFloat = 12
    static let largeSpacing: CGFloat = 32

    // Surfaces
    static let shadowColor = Color.black.opacity(0.05)
    static let shadowRadius: CGFloat = 10
    static let shadowY: CGFloat = 4

    // Content
    static let contentMaxWidth: CGFloat = 1_180

    // Navigation
    static let sidebarMinWidth: CGFloat = 220
    static let sidebarIdealWidth: CGFloat = 250
    static let sidebarMaxWidth: CGFloat = 300
}

enum LumenTypography {
    static let wordmark = Font.system(size: 23, weight: .semibold, design: .serif)
    static let heroTitle = Font.system(size: 34, weight: .semibold, design: .default)
    static let countdown = Font.system(size: 30, weight: .semibold, design: .rounded)
    static let numericCaption = Font.system(size: 11, weight: .medium, design: .monospaced)
}

extension View {
    func lumenHoverEffect() -> some View {
        hoverEffect()
    }
}
