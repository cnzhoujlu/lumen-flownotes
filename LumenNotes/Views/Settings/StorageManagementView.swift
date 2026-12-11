import SwiftUI

struct StorageManagementView: View {
    @AppStorage(PreferenceKeys.storageCacheCleared)
    private var cacheCleared = PreferenceKeys.defaultStorageCacheCleared

    @AppStorage(PreferenceKeys.lastCacheCleanDate)
    private var lastCacheCleanDate = ""

    @AppStorage(PreferenceKeys.lastPDFOptimizeDate)
    private var lastPDFOptimizeDate = ""

    @State private var showCacheConfirmation = false
    @State private var showOptimizeConfirmation = false

    private var usedSpace: String {
        cacheCleared ? "1.8 GB" : "2.1 GB"
    }

    private var cacheSize: String {
        cacheCleared ? "0 MB" : "220 MB"
    }

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 9) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("已用空间")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Spacer()

                        Text(usedSpace)
                            .font(.title3.weight(.semibold))
                            .monospacedDigit()
                    }

                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.primary.opacity(0.08))

                            Capsule()
                                .fill(Color.accentColor)
                                .frame(width: proxy.size.width * (cacheCleared ? 0.78 : 0.84))
                        }
                    }
                    .frame(height: 8)

                    Text("PDF 1.4 GB · 笔记 480 MB · 缓存 \(cacheSize)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section("存储明细") {
                SettingsValueRow(icon: "doc.text", title: "PDF 与讲义", value: "1.4 GB")
                SettingsValueRow(icon: "pencil.and.scribble", title: "笔记与白板", value: "480 MB")
                SettingsValueRow(icon: "shippingbox", title: "缓存", value: cacheSize)
            }

            Section {
                Button {
                    showCacheConfirmation = true
                } label: {
                    Label("清理缓存", systemImage: "trash.slash")
                }
                .disabled(cacheCleared)

                Button {
                    showOptimizeConfirmation = true
                } label: {
                    Label("优化 PDF 存储", systemImage: "doc.badge.gearshape")
                }
            } footer: {
                Text("当前为 Mock 存储管理，不会访问真实文件。\(lastCacheCleanDate.isEmpty ? "" : "上次清理：\(lastCacheCleanDate)")")
            }
        }
        .scrollContentBackground(.hidden)
        .navigationTitle("存储管理")
        .navigationBarTitleDisplayMode(.inline)
        .lumenPageBackground()
        .alert("清理缓存？", isPresented: $showCacheConfirmation) {
            Button("取消", role: .cancel) {}
            Button("清理", role: .destructive) {
                cacheCleared = true
                lastCacheCleanDate = Date.now.formatted(date: .abbreviated, time: .shortened)
                LumenHaptics.impact(.light)
            }
        } message: {
            Text("将清理 220 MB 的 Mock 缓存。Mock 数据不会被删除。")
        }
        .alert("优化 PDF 存储？", isPresented: $showOptimizeConfirmation) {
            Button("取消", role: .cancel) {}
            Button("优化") {
                lastPDFOptimizeDate = Date.now.formatted(date: .abbreviated, time: .shortened)
                LumenHaptics.impact(.light)
            }
        } message: {
            Text("当前仅记录一次 Mock 优化时间，不执行真实压缩。")
        }
    }
}
