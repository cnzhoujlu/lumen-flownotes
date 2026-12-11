import SwiftUI
import UIKit

struct CourseCard: View {
    let course: Course

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 10) {
                    Capsule()
                        .fill(course.color)
                        .frame(width: 4, height: 34)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(course.name)
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .lineLimit(1)

                        Text(course.teacher)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 8)

                    Image(systemName: course.symbol)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(course.color)
                }
                .padding(.horizontal, LumenTheme.cardPadding)
                .padding(.top, LumenTheme.cardPadding)

                CourseCover(symbol: course.symbol, color: course.color)
                    .frame(height: 78)
                    .padding(.horizontal, 8)
                    .padding(.top, 12)

                HStack(spacing: 6) {
                    Text(course.resourceSummary)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Spacer(minLength: 0)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.tertiary)
                }
                .padding(.horizontal, LumenTheme.cardPadding)
                .padding(.vertical, LumenTheme.cardPadding)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(course.name)，\(course.teacher)，\(course.resourceSummary)")
        .accessibilityAddTraits(.isButton)
    }
}

struct ResourceThumbnailCard: View {
    let course: Course
    let resource: CourseResource

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: LumenTheme.smallRadius, style: .continuous)
                        .fill(Color(uiColor: .tertiarySystemFill))

                    RoundedRectangle(cornerRadius: LumenTheme.smallRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    course.color.opacity(0.34),
                                    course.color.opacity(0.08)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Image(systemName: resource.kind.symbol)
                        .font(.system(size: 34, weight: .light))
                        .foregroundStyle(course.color)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

                    HStack {
                        Text(resource.kind.title)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(course.color)

                        Spacer()

                        Text("P\(resource.pageCount)")
                            .font(LumenTypography.numericCaption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                }
                .frame(height: 112)
                .clipShape(RoundedRectangle(cornerRadius: LumenTheme.smallRadius, style: .continuous))
                .padding(8)

                VStack(alignment: .leading, spacing: 6) {
                    Text(resource.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    HStack(spacing: 6) {
                        Text(resource.metadata)
                        Text("·")
                        Text(RelativeTime.string(from: resource.updatedAt))
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                }
                .padding(.horizontal, LumenTheme.cardPadding)
                .padding(.bottom, LumenTheme.cardPadding)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 196, alignment: .topLeading)
        .contentShape(RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(resource.title)，\(resource.kind.title)，\(resource.metadata)")
        .accessibilityAddTraits(.isButton)
    }
}
