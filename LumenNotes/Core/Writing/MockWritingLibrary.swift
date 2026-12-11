import Foundation

enum MockWritingLibrary {
    static var allDocuments: [WritingDocument] {
        MockData.snapshot().courses.flatMap { course in
            course.resources.map { document(for: $0, in: course) }
        }
    }

    static var defaultDocuments: [WritingDocument] {
        guard let chemistry = MockData.snapshot().courses.first else { return [] }
        return chemistry.resources.prefix(3).map { document(for: $0, in: chemistry) }
    }

    static func continueLearningDocuments() -> [WritingDocument] {
        defaultDocuments
    }

    static func documents(for course: Course) -> [WritingDocument] {
        course.resources.map { document(for: $0, in: course) }
    }

    static func document(for resource: CourseResource, in course: Course) -> WritingDocument {
        let pageCount: Int
        let initialPage: Int

        switch resource.kind {
        case .document:
            pageCount = 200
            initialPage = 52
        case .notebook:
            pageCount = max(resource.pageCount, 12)
            initialPage = 8
        case .whiteboard:
            pageCount = max(resource.pageCount, 4)
            initialPage = 3
        }

        return WritingDocument(
            id: resource.id,
            courseID: course.id,
            courseName: course.name,
            title: resource.title,
            symbol: resource.kind.symbol,
            colorHex: course.colorHex,
            kind: resource.kind,
            initialPage: initialPage,
            pageCount: pageCount
        )
    }

    static func newNote(in course: Course) -> WritingDocument {
        WritingDocument(
            id: "new-note-\(UUID().uuidString)",
            courseID: course.id,
            courseName: course.name,
            title: "\(course.name) · 新笔记",
            symbol: ResourceKind.notebook.symbol,
            colorHex: course.colorHex,
            kind: .notebook,
            initialPage: 1,
            pageCount: 12
        )
    }

    static func document(withID documentID: String) -> WritingDocument? {
        allDocuments.first { $0.id == documentID }
    }
}
