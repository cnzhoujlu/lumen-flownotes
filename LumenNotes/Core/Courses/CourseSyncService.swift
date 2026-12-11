import Foundation
import Observation

@MainActor
@Observable
final class CourseSyncService {
    private(set) var isSyncing = false
    private(set) var lastSyncedCount = 0
    private(set) var lastSyncAt: Date?

    private let api: CourseAPI
    private let defaults: UserDefaults
    private let lastSyncKey = PreferenceKeys.lastCourseSyncAt

    init(
        client: NetworkClient = NetworkClientFactory.make(),
        defaults: UserDefaults = .standard
    ) {
        self.api = CloudCourseAPI(client: client)
        self.defaults = defaults

        let stored = defaults.double(forKey: lastSyncKey)
        if stored > 0 {
            lastSyncAt = Date(timeIntervalSince1970: stored)
        }
    }

    func sync(existing: [Course]) async throws -> [Course] {
        guard !isSyncing else { return existing }

        isSyncing = true
        defer { isSyncing = false }

        let remote = try await api.fetchCourses()
        let merged = CourseMapper.merge(remote: remote, existing: existing)

        lastSyncedCount = remote.count
        lastSyncAt = .now
        defaults.set(Date.now.timeIntervalSince1970, forKey: lastSyncKey)
        return merged
    }
}
