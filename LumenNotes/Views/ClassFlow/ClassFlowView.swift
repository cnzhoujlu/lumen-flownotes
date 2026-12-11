import SwiftUI

struct ClassFlowView: View {
    @EnvironmentObject private var sessionState: SessionState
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
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                intro

                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    SectionHeader("课堂记忆流", subtitle: "按时间回看每一段课堂现场")

                    Spacer(minLength: 8)

                    StatusPill(text: "\(sessionState.archivedSessions.count) 段", tint: .secondary)
                }

                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(sessionState.archivedSessions) { session in
                        NavigationLink {
                            ClassFlowArchiveReviewView(session: session)
                        } label: {
                            ClassFlowCard(snapshot: session.snapshot)
                                .frame(minHeight: 200)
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
        .navigationTitle("ClassFlow")
        .navigationBarTitleDisplayMode(.large)
        .lumenPageBackground()
    }

    private var intro: some View {
        GlassCard {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 20) {
                    introCopy
                    Spacer(minLength: 20)
                    introSymbol
                }

                VStack(alignment: .leading, spacing: 20) {
                    introCopy
                    introSymbol
                }
            }
            .padding(24)
        }
    }

    private var introCopy: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("CLASSFLOW")
                .font(.system(size: 11, weight: .semibold))
                .tracking(2.2)
                .foregroundStyle(.tertiary)

            Text("让一节课，可以重新进入。")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.primary)

            Text("课堂书写轨迹、讲义与关键停顿被整理成连续的现场记忆。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: 620, alignment: .leading)
    }

    private var introSymbol: some View {
        ZStack {
            Circle()
                .fill(Color.primary.opacity(0.04))

            Circle()
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                .frame(width: 96, height: 96)

            Image(systemName: "waveform.path.ecg")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(Color.primary.opacity(0.55))
        }
        .frame(width: 120, height: 120)
        .accessibilityHidden(true)
    }
}
