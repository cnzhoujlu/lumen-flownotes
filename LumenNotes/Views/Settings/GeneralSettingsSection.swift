import SwiftUI

struct GeneralSettingsSection: View {
    @AppStorage(PreferenceKeys.defaultLandingPage)
    private var landingPageRaw = PreferenceKeys.defaultLandingPageValue

    @AppStorage(PreferenceKeys.autoLock)
    private var autoLockRaw = PreferenceKeys.defaultAutoLock

    @AppStorage(PreferenceKeys.notificationsEnabled)
    private var notificationsEnabled = PreferenceKeys.defaultNotificationsEnabled

    @AppStorage(PreferenceKeys.lectureReminderEnabled)
    private var lectureReminderEnabled = true

    @AppStorage(PreferenceKeys.dailyReviewReminderEnabled)
    private var dailyReviewReminderEnabled = true

    @AppStorage(PreferenceKeys.hapticsEnabled)
    private var hapticsEnabled = PreferenceKeys.defaultHapticsEnabled

    private var landingPageBinding: Binding<DefaultLandingPage> {
        Binding(
            get: { DefaultLandingPage(rawValue: landingPageRaw) ?? .home },
            set: { landingPageRaw = $0.rawValue }
        )
    }

    private var autoLockBinding: Binding<AutoLockOption> {
        Binding(
            get: { AutoLockOption(rawValue: autoLockRaw) ?? .system },
            set: { autoLockRaw = $0.rawValue }
        )
    }

    var body: some View {
        Section {
            Picker("默认打开页面", selection: landingPageBinding) {
                ForEach(DefaultLandingPage.allCases) { page in
                    Text(page.title)
                        .tag(page)
                }
            }
            .pickerStyle(.menu)

            Picker("自动锁定", selection: autoLockBinding) {
                ForEach(AutoLockOption.allCases) { option in
                    Text(option.title)
                        .tag(option)
                }
            }
            .pickerStyle(.menu)

            Toggle("通知提醒", isOn: $notificationsEnabled)

            Toggle("下一节课提醒", isOn: $lectureReminderEnabled)
                .disabled(!notificationsEnabled)
                .opacity(notificationsEnabled ? 1 : 0.55)

            Toggle("每日复习提醒", isOn: $dailyReviewReminderEnabled)
                .disabled(!notificationsEnabled)
                .opacity(notificationsEnabled ? 1 : 0.55)

            Toggle("触觉反馈", isOn: $hapticsEnabled)
        } header: {
            Text("常规与通知")
        } footer: {
            Text("通知与 1 / 5 分钟自动锁定为 UI 原型；仅“永不”会通过系统 API 关闭空闲计时。“上次未关闭的文档”在当前 Mock 版本回退到上次访问的工作区。触觉反馈作用于标记、拖拽提交与工具栏吸附。")
        }
    }
}
