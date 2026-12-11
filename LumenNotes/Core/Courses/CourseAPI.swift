import Foundation

protocol CourseAPI {
    func fetchCourses() async throws -> [CloudCourseDTO]
}

struct CloudCourseAPI: CourseAPI {
    let client: NetworkClient

    func fetchCourses() async throws -> [CloudCourseDTO] {
        let data = try await client.perform(
            .get(
                "v1/rdb/rest/lumen_courses",
                queryItems: [URLQueryItem(name: "select", value: "*")],
                requiresAuth: true
            )
        )

        let rows: [CloudCourseDTO]
        do {
            rows = try JSONCoding.decoder().decode([CloudCourseDTO].self, from: data)
        } catch {
            throw APIError.decoding("课程数据格式无法识别")
        }

        return rows.filter { $0.deletedAt == nil }
    }
}
