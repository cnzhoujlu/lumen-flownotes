import SwiftUI

struct SidebarView: View {
    @Binding var selection: AppSection?
    let onAccountTap: () -> Void

    @Environment(AppViewModel.self) private var model
    @Environment(AuthStore.self) private var auth

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            brand
            sidebarList
        }
        .safeAreaInset(edge: .bottom) {
            accountButton
        }
        .navigationSplitViewColumnWidth(
            min: LumenTheme.sidebarMinWidth,
            ideal: LumenTheme.sidebarIdealWidth,
            max: LumenTheme.sidebarMaxWidth
        )
    }

    private var brand: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Lumen")
                    .font(LumenTypography.wordmark)
                    .foregroundStyle(.primary)

                Text("NOTES")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(2.0)
                    .foregroundStyle(.tertiary)
            }

            Spacer(minLength: 8)

            Text("\(model.courses.count)")
                .font(LumenTypography.numericCaption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.primary.opacity(0.05), in: Capsule())
                .accessibilityLabel("\(model.courses.count) 门课程")
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 10)
    }

    private var sidebarList: some View {
        List(selection: $selection) {
            Section {
                rows(for: SidebarGroup.workspace)
            } header: {
                Text(SidebarGroup.workspace.title)
            }

            Section {
                rows(for: SidebarGroup.personal)
            } header: {
                Text(SidebarGroup.personal.title)
            }

            Section {
                rows(for: SidebarGroup.settings)
            } header: {
                Text(SidebarGroup.settings.title)
            }
        }
        .listStyle(.sidebar)
        .accessibilityLabel("主导航")
    }

    @ViewBuilder
    private func rows(for group: SidebarGroup) -> some View {
        ForEach(group.sections) { section in
            Label {
                Text(section.title)
            } icon: {
                Image(systemName: section.symbol)
            }
            .tag(section)
            .help(section.title)
            .accessibilityLabel(Text(section.title))
        }
    }

    private var accountButton: some View {
        Button(action: onAccountTap) {
            HStack(spacing: 10) {
                ProfileAvatar(profile: displayProfile, size: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text(auth.isSignedIn ? auth.displayProfile.name : "登录 Lumen")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Text(auth.isSignedIn ? auth.displayProfile.emailDisplay : "同步主 App 课程")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                Image(systemName: auth.isSignedIn ? "chevron.right" : "person.crop.circle.badge.plus")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 0.5)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 10)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(auth.isSignedIn ? "账户 \(auth.displayProfile.name)" : "登录 Lumen")
    }

    private var displayProfile: UserProfile {
        auth.isSignedIn
            ? auth.displayProfile
            : UserProfile(name: "Lumen", email: "", plan: "未登录")
    }
}
