import SwiftUI
import UIKit

struct CourseDetailView: View {
    let course: Course

    @Environment(AppViewModel.self) private var model
    @Environment(ToastCenter.self) private var toast
    @EnvironmentObject private var writingRouter: WritingRouter
    @EnvironmentObject private var sessionState: SessionState
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var filter: ResourceFilter = .all

    private var filteredResources: [CourseResource] {
        model.resources(for: course, filter: filter)
    }

    private var columns: [GridItem] {
        let count = dynamicTypeSize.isAccessibilitySize
            ? 1
            : (horizontalSizeClass == .compact ? 2 : 3)
        return Array(
            repeating: GridItem(.flexible(), spacing: 16, alignment: .top),
            count: count
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                CourseDetailHeader(course: course) {
                    startClass()
                }

                Picker("资料类型", selection: $filter) {
                    ForEach(ResourceFilter.allCases) { filter in
                        Text(filter.title)
                            .tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel("筛选课程资料")

                Group {
                    if filteredResources.isEmpty {
                        ContentUnavailableView(
                            "这个分类还没有资料",
                            systemImage: "tray",
                            description: Text("新建或导入资料后，会显示在这里。")
                        )
                        .frame(maxWidth: .infinity, minHeight: 280)
                    } else {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(filteredResources) { resource in
                                Button {
                                    writingRouter.open(resource: resource, in: course)
                                } label: {
                                    ResourceThumbnailCard(course: course, resource: resource)
                                }
                                .buttonStyle(.plain)
                                .lumenHoverEffect()
                            }
                        }
                        .animation(reduceMotion ? nil : Animation.snappy, value: filter)
                    }
                }
            }
            .frame(maxWidth: LumenTheme.contentMaxWidth)
            .padding(.horizontal, LumenTheme.pagePadding)
            .padding(.top, 8)
            .padding(.bottom, 40)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(course.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Menu {
                    Button {
                        writingRouter.openNewNote(in: course)
                    } label: {
                        Label("新建笔记", systemImage: "pencil.and.scribble")
                    }

                    Button {
                        toast.show("导入 PDF 功能开发中")
                    } label: {
                        Label("导入 PDF", systemImage: "doc.badge.plus")
                    }

                    Button {
                        toast.show("新建白板功能开发中")
                    } label: {
                        Label("新建白板", systemImage: "rectangle.on.rectangle")
                    }
                } label: {
                    Label("新建", systemImage: "plus")
                }
                .help("新建资料")

                Menu {
                    Button {
                        toast.show("重命名课程功能开发中")
                    } label: {
                        Label("重命名课程", systemImage: "character.cursor.ibeam")
                    }

                    Button {
                        toast.show("课程设置功能开发中")
                    } label: {
                        Label("课程设置", systemImage: "slider.horizontal.3")
                    }

                    Divider()

                    Button(role: .destructive) {
                        toast.show("归档课程功能开发中")
                    } label: {
                        Label("归档课程", systemImage: "archivebox")
                    }
                } label: {
                    Label("更多", systemImage: "ellipsis")
                }
                .help("更多课程操作")
            }
        }
        .lumenPageBackground()
    }

    private func startClass() {
        let resources = model.resources(for: course, filter: .all)
        guard let resource = resources.first(where: { $0.kind == .document })
            ?? resources.first
        else {
            toast.show("当前课程还没有可进入课堂的资料")
            return
        }

        let session = ClassFlowMockData.activeSession(
            for: course,
            documentID: resource.id
        )
        sessionState.startSession(session)
        writingRouter.open(resource: resource, in: course)
    }
}

private struct CourseDetailHeader: View {
    let course: Course
    let onEnterClass: () -> Void

    @Environment(\.materialStyle) private var materialStyle
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous)
                .fill(surfaceStyle)

            RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            course.color.opacity(0.34),
                            course.color.opacity(0.08),
                            Color.clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Image(systemName: course.symbol)
                .font(.system(size: 148, weight: .ultraLight))
                .foregroundStyle(Color.white.opacity(0.08))
                .offset(x: 250, y: 26)

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .bottom, spacing: 24) {
                    courseInfo
                    Spacer(minLength: 20)
                    enterClassLink
                }

                VStack(alignment: .leading, spacing: 20) {
                    courseInfo
                    enterClassLink
                }
            }
            .padding(24)
        }
        .frame(minHeight: 200)
        .clipShape(RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.20), lineWidth: 1)
        }
        .shadow(
            color: LumenTheme.shadowColor,
            radius: LumenTheme.shadowRadius,
            y: LumenTheme.shadowY
        )
    }

    private var surfaceStyle: AnyShapeStyle {
        if materialStyle == .matte || reduceTransparency {
            return AnyShapeStyle(Color(uiColor: .secondarySystemGroupedBackground))
        }
        return AnyShapeStyle(.ultraThinMaterial)
    }

    private var courseInfo: some View {
        VStack(alignment: .leading, spacing: 8) {
            StatusPill(text: "课程空间", tint: course.color)

            Text(course.name)
                .font(.largeTitle.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)

            Text(course.teacher)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 16) {
                Label("\(course.noteCount) 本笔记", systemImage: "pencil.and.scribble")
                Label("\(course.fileCount) 个文件", systemImage: "doc.text")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .frame(minWidth: 250, maxWidth: 620, alignment: .leading)
    }

    private var enterClassLink: some View {
        Button(action: onEnterClass) {
            Label("进入课堂", systemImage: "arrow.right.circle.fill")
                .font(.headline)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
    }
}
