import Foundation

enum CourseSymbolMapper {
    static func symbol(colorKey: String?, name: String) -> String {
        let key = colorKey?.lowercased() ?? ""

        switch key {
        case "blue": return "atom"
        case "orange": return "function"
        case "green": return "gyroscope"
        case "rose": return "text.book.closed"
        case "indigo": return "chevron.left.forwardslash.chevron.right"
        default: break
        }

        if name.contains("化学") { return "atom" }
        if name.contains("数学") { return "function" }
        if name.contains("物理") { return "gyroscope" }
        if name.contains("英语") { return "text.book.closed" }
        if name.contains("算法") || name.contains("数据") {
            return "chevron.left.forwardslash.chevron.right"
        }
        return "book.closed.fill"
    }
}

enum CourseMapper {
    static func merge(
        remote: [CloudCourseDTO],
        existing: [Course]
    ) -> [Course] {
        var existingByID: [String: Course] = [:]
        for course in existing {
            existingByID[course.id] = course
        }
        let remoteIDs = Set(remote.map(\.id))

        let mapped = remote.map { row -> Course in
            let local = existingByID[row.id]
            let colorHex = nonEmpty(row.colorHex)
                ?? nonEmpty(local?.colorHex)
                ?? "#3F5FD8"

            return Course(
                id: row.id,
                name: nonEmpty(row.name) ?? local?.name ?? "未命名课程",
                teacher: nonEmpty(row.teacher) ?? local?.teacher ?? "",
                symbol: local?.symbol
                    ?? CourseSymbolMapper.symbol(colorKey: row.colorKey, name: row.name),
                colorHex: colorHex,
                noteCount: local?.noteCount ?? 0,
                fileCount: local?.fileCount ?? 0,
                resources: local?.resources ?? []
            )
        }

        // Course sync is read-only and never deletes a local-only course. This
        // keeps notes and resources that exist only on this device.
        let localOnly = existing.filter { !remoteIDs.contains($0.id) }
        return mapped + localOnly
    }

    private static func nonEmpty(_ value: String?) -> String? {
        guard let value, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        return value
    }
}
