import SwiftUI
import UIKit

struct AssetLibraryPanel: View {
    let onInsert: (AssetItem) -> Void
    let onClose: () -> Void

    @State private var searchText = ""

    private var filteredItems: [AssetItem] {
        let normalized = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return AssetItem.all }
        return AssetItem.all.filter {
            $0.name.localizedCaseInsensitiveContains(normalized)
                || $0.category.title.localizedCaseInsensitiveContains(normalized)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    ForEach(AssetCategory.allCases) { category in
                        let items = filteredItems.filter { $0.category == category }
                        if !items.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(category.title)
                                    .font(.headline)
                                    .foregroundStyle(.primary)

                                LazyVGrid(
                                    columns: Array(
                                        repeating: GridItem(.flexible(), spacing: 10),
                                        count: 4
                                    ),
                                    spacing: 10
                                ) {
                                    ForEach(items) { item in
                                        Button {
                                            onInsert(item)
                                        } label: {
                                            VStack(spacing: 7) {
                                                Image(systemName: item.symbol)
                                                    .font(.system(size: 24, weight: .regular))
                                                    .frame(height: 28)

                                                Text(item.name)
                                                    .font(.caption)
                                                    .lineLimit(1)
                                            }
                                            .foregroundStyle(.primary)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 78)
                                            .background {
                                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                    .fill(Color.primary.opacity(0.04))
                                            }
                                            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                        }
                                        .buttonStyle(.plain)
                                        .draggable(item)
                                        .accessibilityLabel(item.name)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .scrollContentBackground(.hidden)
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .toolbarBackground(
                Color(uiColor: .secondarySystemGroupedBackground),
                for: .navigationBar
            )
            .toolbarBackground(.visible, for: .navigationBar)
            .navigationTitle("素材库")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "搜索电路、化学或几何元件"
            )
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭", action: onClose)
                }
            }
        }
        .background(Color(uiColor: .secondarySystemGroupedBackground))
    }
}
