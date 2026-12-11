import SwiftUI

@main
struct LumenNotesApp: App {
    @StateObject private var sessionState = SessionState()

    var body: some Scene {
        WindowGroup("Lumen Notes") {
            AppRootView()
                .environmentObject(sessionState)
        }

        WindowGroup("Writing", id: "writing", for: WritingWindowPayload.self) { payload in
            WritingWindowRoot(payload: payload.wrappedValue)
                .environmentObject(sessionState)
        }
    }
}
