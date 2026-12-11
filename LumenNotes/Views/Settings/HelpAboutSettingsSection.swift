import SwiftUI

struct HelpAboutSettingsSection: View {
    private let tutorialURL = URL(string: "https://lumen-notes.example.com/guide")!
    private let feedbackURL = URL(string: "mailto:feedback@lumen-notes.app?subject=Lumen%20Notes%20Feedback")!
    private let privacyURL = URL(string: "https://lumen-notes.example.com/privacy")!
    private let termsURL = URL(string: "https://lumen-notes.example.com/terms")!

    var body: some View {
        Section {
            Link(destination: tutorialURL) {
                Label("使用教程", systemImage: "book")
            }

            Link(destination: feedbackURL) {
                Label("意见反馈", systemImage: "envelope")
            }

            Link(destination: privacyURL) {
                Label("隐私政策", systemImage: "hand.raised")
            }

            Link(destination: termsURL) {
                Label("服务条款", systemImage: "doc.text")
            }

            NavigationLink {
                AboutLumenView()
            } label: {
                Label("关于 Lumen Notes", systemImage: "info.circle")
            }
        } header: {
            Text("帮助与关于")
        } footer: {
            Text("教程、隐私与服务条款使用系统 Link 打开外部页面；意见反馈唤起系统邮件。")
        }
    }
}
