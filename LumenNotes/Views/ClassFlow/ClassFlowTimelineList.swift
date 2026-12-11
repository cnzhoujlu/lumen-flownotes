import SwiftUI
import UIKit

struct ClassFlowTimelineList: View {
    let events: [TimelineEvent]
    @Binding var selectedEventID: TimelineEvent.ID?
    @Binding var scrollTarget: TimelineEvent.ID?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 8) {
                    header

                    ForEach(events) { event in
                        Button {
                            selectedEventID = event.id
                        } label: {
                            row(for: event)
                        }
                        .buttonStyle(.plain)
                        .id(event.id)
                        .accessibilityAddTraits(
                            selectedEventID == event.id
                                ? AccessibilityTraits.isSelected
                                : AccessibilityTraits()
                        )
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 16)
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
            .onChange(of: scrollTarget) { _, target in
                guard let target else { return }
                if reduceMotion {
                    proxy.scrollTo(target, anchor: .center)
                } else {
                    withAnimation(.easeOut(duration: 0.2)) {
                        proxy.scrollTo(target, anchor: .center)
                    }
                }
                scrollTarget = nil
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("时间线")
                .font(.headline)

            Text("\(events.count) 个课堂节点 · 点击跳转画布")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.bottom, 6)
    }

    private func row(for event: TimelineEvent) -> some View {
        let isSelected = selectedEventID == event.id

        return HStack(alignment: .top, spacing: 11) {
            VStack(spacing: 4) {
                Text(event.timeText)
                    .font(.caption.monospaced().weight(.medium))
                    .foregroundStyle(isSelected ? event.color : .secondary)

                Circle()
                    .fill(event.color.opacity(isSelected ? 1 : 0.45))
                    .frame(width: 7, height: 7)
            }
            .frame(width: 48, alignment: .leading)

            Image(systemName: event.symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(event.color)
                .frame(width: 30, height: 30)
                .background(
                    Circle()
                        .fill(event.color.opacity(isSelected ? 0.16 : 0.08))
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(event.title)
                    .font(.subheadline.weight(isSelected ? .semibold : .medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(event.detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text("P \(event.page)")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if isSelected {
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(event.color)
                    .padding(.top, 8)
            }
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 10)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(
                    isSelected
                        ? event.color.opacity(0.10)
                        : Color(uiColor: .secondarySystemGroupedBackground)
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(
                    isSelected ? event.color.opacity(0.45) : Color.primary.opacity(0.06),
                    lineWidth: 1
                )
        }
        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
