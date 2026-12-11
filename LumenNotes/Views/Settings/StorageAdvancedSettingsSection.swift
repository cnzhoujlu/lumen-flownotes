import SwiftUI

struct StorageAdvancedSettingsSection: View {
    @AppStorage(PreferenceKeys.storageCacheCleared)
    private var cacheCleared = PreferenceKeys.defaultStorageCacheCleared

    @AppStorage(PreferenceKeys.lastCacheCleanDate)
    private var lastCacheCleanDate = ""

    @AppStorage(PreferenceKeys.lastPDFOptimizeDate)
    private var lastPDFOptimizeDate = ""

    @Environment(ToastCenter.self) private var toast
    @State private var showResetConfirmation = false

    private var usedSpace: String {
        cacheCleared ? "1.8 GB" : "2.1 GB"
    }

    private var exportText: String {
        """
        Lumen Notes Mock Export
        Courses: 4
        Notes: 18
        ClassFlow sessions: 4
        Review layers: in-memory only
        Exported at: \(Date.now.formatted())
        """
    }

    var body: some View {
        Section {
            SettingsSubpageLink(
                icon: "externaldrive",
                title: "存储管理",
                subtitle: "已用 \(usedSpace)"
            ) {
                StorageManagementView()
            }

            ShareLink(item: exportText) {
                Label("导出所有数据", systemImage: "square.and.arrow.up")
            }

            SettingsSubpageLink(
                icon: "trash",
                title: "回收站",
                subtitle: "已删除项目保留 30 天"
            ) {
                TrashView()
            }

            if !lastCacheCleanDate.isEmpty {
                SettingsValueRow(
                    icon: "clock.arrow.circlepath",
                    title: "上次清理缓存",
                    value: lastCacheCleanDate
                )
            }

            if !lastPDFOptimizeDate.isEmpty {
                SettingsValueRow(
                    icon: "doc.badge.gearshape",
                    title: "上次优化 PDF",
                    value: lastPDFOptimizeDate
                )
            }

            Button(role: .destructive) {
                showResetConfirmation = true
            } label: {
                Label("重置所有设置", systemImage: "arrow.counterclockwise")
            }
        } header: {
            Text("存储与高级")
        } footer: {
            Text("存储数字、缓存清理、PDF 优化、回收站与导出均为 Mock；不会删除真实文件或发起网络请求。重置设置会清除本机 lumen.* 偏好。")
        }
        .alert("重置所有设置？", isPresented: $showResetConfirmation) {
            Button("取消", role: .cancel) {}
            Button("重置", role: .destructive) {
                PreferenceKeys.resetAllSettings()
                toast.show("所有设置已恢复默认")
            }
        } message: {
            Text("外观、工具栏、ClassFlow 与回放偏好都会恢复默认。Mock 业务数据不受影响。")
        }
    }
}
