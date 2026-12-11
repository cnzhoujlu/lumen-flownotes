import SwiftUI

private struct MaterialStyleEnvironmentKey: EnvironmentKey {
    static let defaultValue: MaterialStyle = .glass
}

extension EnvironmentValues {
    var materialStyle: MaterialStyle {
        get { self[MaterialStyleEnvironmentKey.self] }
        set { self[MaterialStyleEnvironmentKey.self] = newValue }
    }
}
