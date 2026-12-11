import Foundation

/// A separate installation identifier for Lumen Notes. It is not shared with
/// the main Lumen app and is never used to claim a device slot in Stage 5.
enum LumenDeviceIdentity {
    private static let key = "lumenotes.deviceId"

    static var current: String {
        let defaults = UserDefaults.standard
        if let value = defaults.string(forKey: key), !value.isEmpty {
            return value
        }

        let value = UUID().uuidString
        defaults.set(value, forKey: key)
        return value
    }
}
