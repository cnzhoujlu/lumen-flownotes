import SwiftUI

struct HomeMidSection: View {
    let courses: [Course]
    let activities: [RecentActivity]
    let onOpenCourses: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 20) {
                MyCoursesPanel(
                    courses: courses,
                    onOpenCourses: onOpenCourses
                )
                .frame(minWidth: 420, maxWidth: .infinity, alignment: .topLeading)

                RecentActivityPanel(activities: activities)
                    .frame(width: 360)
            }

            VStack(alignment: .leading, spacing: 20) {
                MyCoursesPanel(
                    courses: courses,
                    onOpenCourses: onOpenCourses
                )

                RecentActivityPanel(activities: activities)
            }
        }
    }
}

struct MyCoursesPanel: View {
    let courses: [Course]
    let onOpenCourses: () -> Void

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        let count = (horizontalSizeClass == .compact || dynamicTypeSize.isAccessibilitySize) ? 1 : 2
        return Array(
            repeating: GridItem(.flexible(), spacing: 16, alignment: .top),
            count: count
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                SectionHeader("我的课程", subtitle: "最近打开的四门课程")

                Spacer(minLength: 8)

                Button(action: onOpenCourses) {
                    HStack(spacing: 4) {
                        Text("查看全部")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("查看全部课程")
            }

            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(Array(courses.prefix(4))) { course in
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
    }
}

struct RecentActivityPanel: View {
    let activities: [RecentActivity]

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var listHeight: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? 540 : 304
    }

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    SectionHeader("最近活动")

                    Spacer(minLength: 8)

                    StatusPill(text: "\(activities.count) 条", tint: .secondary)
                }
                .padding(.horizontal, LumenTheme.cardPadding)
                .padding(.top, LumenTheme.cardPadding)

                List {
                    ForEach(activities) { activity in
                        ActivityRow(activity: activity)
                            .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .scrollDisabled(true)
                .frame(height: listHeight)
                .padding(.horizontal, LumenTheme.cardPadding)
                .padding(.bottom, 6)
            }
        }
    }
}

struct ClassFlowRail: View {
    let onOpenAll: () -> Void

    @EnvironmentObject private var sessionState: SessionState

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                SectionHeader("ClassFlow 记忆流", subtitle: "回到任何一段课堂现场")

                Spacer(minLength: 8)

                Button(action: onOpenAll) {
                    HStack(spacing: 4) {
                        Text("查看全部")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("查看全部 ClassFlow")
            }

            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: 16) {
                    ForEach(Array(sessionState.archivedSessions.prefix(3))) { session in
                        NavigationLink {
                            ClassFlowArchiveReviewView(session: session)
                        } label: {
                            ClassFlowCard(snapshot: session.snapshot)
                                .frame(width: 292)
                        }
                        .buttonStyle(.plain)
                        .lumenHoverEffect()
                    }
                }
                .scrollTargetLayout()
                .padding(.vertical, 2)
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollIndicators(.hidden)
        }
    }
}
