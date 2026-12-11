import SwiftUI

enum AppearanceMode: String, CaseIterable, Identifiable, Hashable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "跟随系统"
        case .light: "浅色"
        case .dark: "深色"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

enum MaterialStyle: String, CaseIterable, Identifiable, Hashable {
    case glass
    case matte

    var id: String { rawValue }

    var title: String {
        switch self {
        case .glass: "标准玻璃"
        case .matte: "哑光"
        }
    }

    var description: String {
        switch self {
        case .glass: "使用系统材质，保留半透明层次。"
        case .matte: "使用不透明背景，减少视觉干扰。"
        }
    }
}

enum PreferenceKeys {
    static let appearanceMode = "lumen.appearanceMode"
    static let materialStyle = "lumen.materialStyle"
    static let accentColorHex = "lumen.accentColorHex"
    static let selectedSection = "lumen.selectedSection"

    static let defaultAppearance = AppearanceMode.system.rawValue
    static let defaultMaterial = MaterialStyle.glass.rawValue
    static let defaultAccentHex = "#3F5FD8"
}
