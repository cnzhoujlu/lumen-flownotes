import Foundation
import Observation
import SwiftUI

@Observable
final class AppViewModel {
    private(set) var courses: [Course]
    let continueLearning: ContinueLearning
    let nextClass: UpcomingClass
    let activities: [RecentActivity]
    let classFlows: [ClassFlowSnapshot]
    let profile: UserProfile

    init(data: MockData.Snapshot) {
        courses = data.courses
        continueLearning = data.continueLearning
        nextClass = data.nextClass
        activities = data.activities
        classFlows = data.classFlows
        profile = data.profile
    }

    func course(id: String) -> Course? {
        courses.first { $0.id == id }
    }

    func replaceCourses(_ courses: [Course]) {
        self.courses = courses
    }

    func resources(for course: Course, filter: ResourceFilter) -> [CourseResource] {
        course.resources
            .filter(filter.includes)
            .sorted { $0.updatedAt > $1.updatedAt }
    }

    func searchCourses(query: String) -> [Course] {
        let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return [] }

        return courses.filter {
            $0.name.localizedCaseInsensitiveContains(normalized)
                || $0.teacher.localizedCaseInsensitiveContains(normalized)
        }
    }

    func searchResources(query: String) -> [ResourceHit] {
        let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return [] }

        return courses.flatMap { course in
            course.resources
                .filter {
                    $0.title.localizedCaseInsensitiveContains(normalized)
                        || $0.kind.title.localizedCaseInsensitiveContains(normalized)
                }
                .map { ResourceHit(course: course, resource: $0) }
        }
        .sorted { $0.resource.updatedAt > $1.resource.updatedAt }
    }
}
