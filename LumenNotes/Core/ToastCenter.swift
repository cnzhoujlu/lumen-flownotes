import Observation

@Observable
final class ToastCenter {
    var message: String?

    func show(_ message: String) {
        self.message = message
    }

    func dismiss() {
        message = nil
    }
}
