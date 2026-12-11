import Foundation
import SwiftUI

struct WritingWindowRoot: View {
    @State private var activePayload: WritingWindowPayload?

    init(payload: WritingWindowPayload?) {
        _activePayload = State(initialValue: payload)
    }

    var body: some View {
        WritingView(
            documents: activeDocuments,
            preferredDocumentID: activePayload?.documentID,
            isWindowScene: true
        )
        .id(activePayload?.documentID ?? "default-writing-window")
        .onContinueUserActivity(WritingActivity.type) { activity in
            guard let document = WritingActivity.document(from: activity) else { return }
            activePayload = WritingWindowPayload(document: document)
        }
    }

    private var activeDocuments: [WritingDocument] {
        guard let document = activePayload?.document else {
            return MockWritingLibrary.defaultDocuments
        }
        return [document]
    }
}
