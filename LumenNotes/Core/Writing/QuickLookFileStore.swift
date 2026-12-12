import Foundation

enum QuickLookFileStore {
    static func copyForPreview(_ url: URL) -> URL? {
        guard let data = try? Data(contentsOf: url) else { return nil }

        let destination = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(url.pathExtension)
        do {
            try data.write(to: destination, options: .atomic)
            return destination
        } catch {
            return nil
        }
    }
}
