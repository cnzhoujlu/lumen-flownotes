import Foundation
import SwiftUI

struct GlobalSearchView: View {
    @Environment(AppViewModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    @StateObject private var writingRouter = WritingRouter()
    @EnvironmentObject private var sessionState: SessionState
    @State private var query = ""

    private var normalizedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var matchingCourses: [Course] {
        model.searchCourses(query: normalizedQuery)
    }

    private var matchingResources: [ResourceHit] {
        model.searchResources(query: normalizedQuery)
    }

    private var hasResults: Bool {
        !matchingCourses.isEmpty || !matchingResources.isEmpty
    }

    private var writingLaunch: Binding<WritingLaunch?> {
        Binding(
            get: { writingRouter.launch },
            set: { writingRouter.launch = $0 }
        )
    }

    var body: some View {
        NavigationStack {
            Group {
                if normalizedQuery.isEmpty {
                    ContentUnavailableView(
                        "搜索 Lumen Notes",
                        systemImage: "magnifyingglass",
                        description: Text("输入课程、笔记、PDF 或白板名称。")
                    )
                } else if !hasResults {
                    ContentUnavailableView(
                        "没有找到结果",
                        systemImage: "magnifyingglass",
                        description: Text("换一个关键词试试。")
                    )
                } else {
                    resultsList
                }
            }
            .navigationTitle("搜索")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $query,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "搜索课程、笔记与 PDF"
            )
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        dismiss()
                    }
                }
            }
            .lumenPageBackground()
        }
        .environmentObject(writingRouter)
        .fullScreenCover(
            item: writingLaunch,
            onDismiss: { writingRouter.launch = nil }
        ) { launch in
            WritingView(
                documents: launch.documents,
                preferredDocumentID: launch.preferredDocumentID
            )
            .environmentObject(sessionState)
        }
    }

    private var resultsList: some View {
        List {
            if !matchingCourses.isEmpty {
                Section("课程") {
                    ForEach(matchingCourses) { course in
                        NavigationLink {
                            CourseDetailView(course: course)
                        } label: {
                            HStack(spacing: 12) {
                                CourseCover(
                                    symbol: course.symbol,
                                    color: course.color,
                                    cornerRadius: 12,
                                    symbolSize: 18
                                )
                                .frame(width: 46, height: 46)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(course.name)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.primary)

                                    Text(course.teacher)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }

            if !matchingResources.isEmpty {
                Section("资料") {
                    ForEach(matchingResources) { hit in
                        Button {
                            writingRouter.open(resource: hit.resource, in: hit.course)
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(hit.course.color.opacity(0.12))

                                    Image(systemName: hit.resource.kind.symbol)
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundStyle(hit.course.color)
                                }
                                .frame(width: 38, height: 38)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(hit.resource.title)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)

                                    Text("\(hit.course.name) · \(hit.resource.metadata)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }
}
