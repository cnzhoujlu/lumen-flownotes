import Foundation

struct CloudCourseDTO: Decodable, Sendable {
    let id: String
    let name: String
    let teacher: String?
    let colorKey: String?
    let colorHex: String?
    let source: String?
    let createdAt: Date?
    let updatedAt: Date?
    let deletedAt: Date?
}
