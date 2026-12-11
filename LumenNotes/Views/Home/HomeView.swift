import SwiftUI

struct HomeView: View {
    @Environment(AppViewModel.self) private var model

    let onOpenSection: (AppSection) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LumenTheme.pageSpacing) {
                ContinueLearningHero(item: model.continueLearning)

                NextClassCard(upcoming: model.nextClass)

                HomeMidSection(
                    courses: model.courses,
                    activities: model.activities,
                    onOpenCourses: { onOpenSection(.courses) }
                )

                ClassFlowRail(
                    onOpenAll: { onOpenSection(.classFlow) }
                )
            }
            .frame(maxWidth: LumenTheme.contentMaxWidth)
            .padding(.horizontal, LumenTheme.pagePadding)
            .padding(.top, 8)
            .padding(.bottom, 40)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("首页")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                CourseSyncButton()
            }
        }
        .lumenPageBackground()
    }
}
