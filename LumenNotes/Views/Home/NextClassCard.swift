import SwiftUI

struct NextClassCard: View {
    let upcoming: UpcomingClass

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GlassCard {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 20) {
                    classInfo
                    countdownBlock
                    enterButton
                }

                VStack(alignment: .leading, spacing: 16) {
                    classInfo

                    HStack(alignment: .bottom, spacing: 16) {
                        countdownBlock
                        Spacer(minLength: 12)
                        enterButton
                    }
                }
            }
            .padding(20)
        }
        .accessibilityElement(children: .contain)
    }

    private var classInfo: some View {
        HStack(spacing: 12) {
            CourseCover(
                symbol: upcoming.symbol,
                color: upcoming.color,
                symbolSize: 28
            )
            .frame(width: 78, height: 78)

            VStack(alignment: .leading, spacing: 4) {
                Text("下一节课")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text(upcoming.courseName)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                HStack(spacing: 5) {
                    Text(upcoming.teacher)
                    Text("·")
                    Text(upcoming.room)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)

                Text(upcoming.startText)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(minWidth: 240, maxWidth: .infinity, alignment: .leading)
    }

    private var countdownBlock: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            VStack(alignment: .trailing, spacing: 2) {
                Text(upcoming.countdown(at: context.date))
                    .font(LumenTypography.countdown)
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(reduceMotion ? nil : Animation.snappy, value: context.date)

                Text("后开始")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(minWidth: 132, alignment: .trailing)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("距离上课还有 \(upcoming.countdown(at: context.date))")
        }
    }

    private var enterButton: some View {
        NavigationLink {
            FeaturePlaceholderView(
                title: "进入课堂",
                systemImage: "video.fill",
                detail: "ClassFlow 课堂与实时协作将在下一阶段接入。"
            )
        } label: {
            Label("进入课堂", systemImage: "arrow.right.circle.fill")
                .font(.subheadline.weight(.semibold))
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
    }
}
