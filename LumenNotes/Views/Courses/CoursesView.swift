import SwiftUI

struct CoursesView: View {
    @Environment(AppViewModel.self) private var model
    @Environment(ToastCenter.self) private var toast
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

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
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    SectionHeader("全部课程", subtitle: "课程、资料与课堂都从这里开始")

                    Spacer(minLength: 8)

                    Text("\(model.courses.count) 门")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.primary.opacity(0.05), in: Capsule())
                }

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(model.courses) { course in
                        NavigationLink {
                            CourseDetailView(course: course)
                        } label: {
                            CourseCard(course: course)
                        }
                        .buttonStyle(.plain)
                        .lumenHoverEffect()
                    }
                }
            }
            .frame(maxWidth: LumenTheme.contentMaxWidth)
            .padding(.horizontal, LumenTheme.pagePadding)
            .padding(.top, 8)
            .padding(.bottom, 40)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("课程")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                CourseSyncButton()

                Button {
                    toast.show("新建课程功能开发中")
                } label: {
                    Label("新建课程", systemImage: "plus.app.fill")
                }
                .help("新建课程")
            }
        }
        .lumenPageBackground()
    }
}
