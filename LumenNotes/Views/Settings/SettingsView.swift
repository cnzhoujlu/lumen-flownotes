import SwiftUI

struct SettingsView: View {
    var body: some View {
        Form {
            AccountSyncSettingsSection()
            AppearanceSettingsSection()
            GeneralSettingsSection()
            WritingToolbarSettingsSection()
            ClassFlowSettingsSection()
            PlaybackReviewSettingsSection()
            StorageAdvancedSettingsSection()
            HelpAboutSettingsSection()
        }
        .scrollContentBackground(.hidden)
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.large)
        .lumenPageBackground()
    }
}
