import Combine
import Foundation

struct WritingLaunch: Identifiable {
    let id = UUID()
    let documents: [WritingDocument]
    let preferredDocumentID: String?
    let preferredPage: Int?

    init(
        documents: [WritingDocument],
        preferredDocumentID: String?,
        preferredPage: Int? = nil
    ) {
        self.documents = documents
        self.preferredDocumentID = preferredDocumentID
        self.preferredPage = preferredPage
    }
}

@MainActor
final class WritingRouter: ObservableObject {
    @Published var launch: WritingLaunch?

    func open(document: WritingDocument, page: Int? = nil) {
        launch = WritingLaunch(
            documents: [document],
            preferredDocumentID: document.id,
            preferredPage: page
        )
    }

    func open(resource: CourseResource, in course: Course) {
        let documents = MockWritingLibrary.documents(for: course)
        launch = WritingLaunch(
            documents: documents,
            preferredDocumentID: resource.id
        )
    }

    func openNewNote(in course: Course) {
        open(document: MockWritingLibrary.newNote(in: course))
    }

    func openContinueLearning(_ item: ContinueLearning) {
        let documents = MockWritingLibrary.continueLearningDocuments()
        let preferred = documents.first(where: { $0.kind == .document })?.id
            ?? documents.first?.id
            ?? item.resource.id

        launch = WritingLaunch(
            documents: documents,
            preferredDocumentID: preferred
        )
    }

    func dismiss() {
        launch = nil
    }
}
