import SwiftUI

struct AccountView: View {
    @Environment(AuthStore.self) private var auth
    @Environment(\.lumenAccent) private var accent

    @AppStorage(PreferenceKeys.lastCourseSyncAt)
    private var lastCourseSyncAt = 0.0

    @State private var showSignOutConfirm = false
    @State private var isLoginPresented = false

    private var profile: UserProfile {
        auth.isSignedIn
            ? auth.displayProfile
            : UserProfile(name: "Lumen", email: "", plan: "未登录")
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                ProfileAvatar(profile: profile, size: 92)
                    .overlay {
                        Circle()
                            .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
                    }

                if auth.isSignedIn {
                    signedInContent
                } else {
                    signedOutContent
                }
            }
            .frame(maxWidth: 560)
            .padding(.horizontal, LumenTheme.pagePadding)
            .padding(.top, 28)
            .padding(.bottom, 40)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("账户")
        .navigationBarTitleDisplayMode(.inline)
        .lumenPageBackground()
        .sheet(isPresented: $isLoginPresented) {
            NavigationStack {
                LoginView()
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .confirmationDialog("退出登录？", isPresented: $showSignOutConfirm, titleVisibility: .visible) {
            Button("退出登录", role: .destructive) {
                auth.signOut()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("退出后本地笔记与资源仍会保留，重新登录即可继续同步课程。")
        }
    }

    private var signedInContent: some View {
        VStack(spacing: 24) {
            VStack(spacing: 6) {
                Text(profile.name)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.primary)

                Text(profile.emailDisplay)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                StatusPill(text: profile.plan, tint: accent)
                    .padding(.top, 4)
            }

            GlassCard {
                VStack(spacing: 0) {
                    accountRow("账户类型", value: profile.plan)
                    Divider().padding(.leading, 16)
                    accountRow("登录方式", value: auth.session?.provider.label ?? "Lumen 主 App")
                    Divider().padding(.leading, 16)
                    accountRow("上次同步", value: lastSyncText)
                    Divider().padding(.leading, 16)
                    accountRow("数据来源", value: "Lumen 主 App · 只读课程")
                }
            }

            Button {
                auth.signOut()
            } label: {
                Label("退出登录", systemImage: "rectangle.portrait.and.arrow.right")
                    .frame(maxWidth: 320)
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .tint(.red)
        }
    }

    private var signedOutContent: some View {
        VStack(spacing: 16) {
            Text("还没有登录")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)

            Text("登录 Lumen 主 App 账号后，可以从云端同步课程元数据。Apple 登录为主，手机号验证码为辅。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                isLoginPresented = true
            } label: {
                Label("登录 Lumen", systemImage: "person.crop.circle.badge.plus")
                    .frame(maxWidth: 320)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .tint(accent)
            .accessibilityIdentifier("account.login")
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: LumenTheme.cardRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
        }
    }

    private var lastSyncText: String {
        guard lastCourseSyncAt > 0 else { return "尚未同步" }
        return Date(timeIntervalSince1970: lastCourseSyncAt)
            .formatted(date: .abbreviated, time: .shortened)
    }

    private func accountRow(_ title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .foregroundStyle(.primary)

            Spacer(minLength: 12)

            Text(value)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
