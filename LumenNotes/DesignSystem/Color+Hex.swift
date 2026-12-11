import Foundation
import SwiftUI
import UIKit

extension Color {
    /// Creates a color from `#RRGGBB`, `RRGGBB`, `#RRGGBBAA`, or `#RGB`.
    init(hex: String) {
        let cleaned = hex
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")

        var red: Double = 0
        var green: Double = 0
        var blue: Double = 0
        var alpha: Double = 1

        switch cleaned.count {
        case 8:
            var value: UInt64 = 0
            Scanner(string: cleaned).scanHexInt64(&value)
            red = Double((value >> 24) & 0xFF) / 255
            green = Double((value >> 16) & 0xFF) / 255
            blue = Double((value >> 8) & 0xFF) / 255
            alpha = Double(value & 0xFF) / 255
        case 6:
            var value: UInt64 = 0
            Scanner(string: cleaned).scanHexInt64(&value)
            red = Double((value >> 16) & 0xFF) / 255
            green = Double((value >> 8) & 0xFF) / 255
            blue = Double(value & 0xFF) / 255
        case 3:
            let characters = Array(cleaned)
            func component(_ character: Character) -> Double {
                guard let value = Int(String(character), radix: 16) else { return 0 }
                return Double(value * 17) / 255
            }
            red = component(characters[0])
            green = component(characters[1])
            blue = component(characters[2])
        default:
            red = 0.5
            green = 0.5
            blue = 0.5
        }

        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }

    static func adaptive(light: String, dark: String) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }

    var hexString: String {
        let resolved = UIColor(self).resolvedColor(
            with: UITraitCollection(userInterfaceStyle: .light)
        )

        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        func channel(_ value: CGFloat) -> Int {
            min(255, max(0, Int(round(value * 255))))
        }

        if resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
            return String(
                format: "#%02X%02X%02X",
                channel(red),
                channel(green),
                channel(blue)
            )
        }

        var white: CGFloat = 0
        if resolved.getWhite(&white, alpha: &alpha) {
            let value = channel(white)
            return String(format: "#%02X%02X%02X", value, value, value)
        }

        return PreferenceKeys.defaultAccentHex
    }
}
