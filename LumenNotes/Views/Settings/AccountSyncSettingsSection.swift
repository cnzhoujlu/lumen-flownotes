import SwiftUI

struct AccountSyncSettingsSection: View {
    @Environment(AuthStore.self) private var auth

    @AppStorage(PreferenceKeys.syncOverWiFiOnly)
    private var syncOverWiFiOnly = PreferenceKeys.defaultSyncOverWiFiOnly
    @AppStorage(PreferenceKeys.lastCourseSyncAt)
    private var lastCourseSyncAt = 0.0

    var body: some View {
        Section {
            NavigationLink {
                AccountView()
            } label: {
                AccountCard()
            }

            SettingsStatusRow(
                icon: "person.crop.circle.badge.checkmark",
                title: "Lumen 主 App",
                status: auth.isSignedIn ? "已连接" : "未登录",
                tint: auth.isSignedIn ? Color.green : Color.secondary
            )

            SettingsValueRow(
                icon: "icloud",
                title: "上次同步",
                value: lastSyncText,
                tint: .blue
            )

            Toggle("仅 Wi-Fi 下同步", isOn: $syncOverWiFiOnly)
        } header: {
            Text("账户与同步")
        } footer: {
            Text("当前为本地 Mock 网络。Apple 登录为主，手机号验证码为辅；不请求真实短信、不上传笔记、不发起真实网络请求。")
        }
    }

    private var lastSyncText: String {
        guard lastCourseSyncAt > 0 else { return "尚未同步" }
        return Date(timeIntervalSince1970: lastCourseSyncAt)
            .formatted(date: .abbreviated, time: .shortened)
    }
}
