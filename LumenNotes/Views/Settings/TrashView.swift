import SwiftUI

struct TrashView: View {
    private struct DeletedItem: Identifiable {
        let id = UUID()
        let title: String
        let detail: String
        let symbol: String
        let daysLeft: Int
    }

    @State private var items: [DeletedItem] = [
        DeletedItem(
            title: "配位场分裂能 · 草稿",
            detail: "笔记 · 昨天删除",
            symbol: "pencil.and.scribble",
            daysLeft: 29
        ),
        DeletedItem(
            title: "旧版无机化学讲义",
            detail: "PDF · 3 天前删除",
            symbol: "doc.text",
            daysLeft: 27
        ),
        DeletedItem(
            title: "晶格能白板",
            detail: "白板 · 8 天前删除",
            symbol: "rectangle.on.rectangle",
            daysLeft: 22
        )
    ]

    @State private var showClearConfirmation = false

    var body: some View {
        Form {
            Section {
                if items.isEmpty {
                    ContentUnavailableView(
                        "回收站为空",
                        systemImage: "trash",
                        description: Text("已删除的笔记与文件会在这里保留 30 天。")
                    )
                } else {
                    ForEach(items) { item in
                        HStack(spacing: 12) {
                            Image(systemName: item.symbol)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(.secondary)
                                .frame(width: 26)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.title)
                                    .font(.subheadline)
                                    .lineLimit(1)

                                Text(item.detail)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer(minLength: 8)

                            Text("\(item.daysLeft) 天")
                                .font(.caption2.monospaced())
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 2)
                    }
                }
            } footer: {
                Text("Mock 回收站：项目保留 30 天，不写入真实文件。")
            }

            if !items.isEmpty {
                Section {
                    Button(role: .destructive) {
                        showClearConfirmation = true
                    } label: {
                        Label("清空回收站", systemImage: "trash.slash")
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .navigationTitle("回收站")
        .navigationBarTitleDisplayMode(.inline)
        .lumenPageBackground()
        .alert("清空回收站？", isPresented: $showClearConfirmation) {
            Button("取消", role: .cancel) {}
            Button("清空", role: .destructive) {
                items.removeAll()
                LumenHaptics.impact(.medium)
            }
        } message: {
            Text("此操作只会清空 Mock 列表，不会删除真实文件。")
        }
    }
}
