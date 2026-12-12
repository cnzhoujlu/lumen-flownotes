import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct WritingTopBar: View {
    @ObservedObject var workspace: WritingWorkspace
    let state: DrawingState
    let onBack: () -> Void
    let onOpenSidebar: () -> Void

    @Environment(\.openWindow) private var openWindow
    @EnvironmentObject private var sessionState: SessionState

    @State private var isRenaming = false
    @State private var draftTitle = ""
    @State private var expandedTab: WritingTab?

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onBack) {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("返回")
            .accessibilityLabel("返回")

            Button(action: onOpenSidebar) {
                Image(systemName: "sidebar.left")
                    .font(.system(size: 16, weight: .medium))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("页面与文件")
            .accessibilityLabel("打开侧边栏")

            WritingTabStrip(
                workspace: workspace,
                expandedTab: $expandedTab,
                onRename: { tab in
                    workspace.switchToTab(tab.id)
                    draftTitle = tab.document.title
                    isRenaming = true
                },
                onDuplicate: { tab in
                    workspace.switchToTab(tab.id)
                    workspace.duplicateActiveTab()
                },
                onMove: { tab, course in
                    workspace.moveTab(tab.id, to: course)
                }
            )
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)

            ClassFlowIndicator(state: state)

            pageBadge
                .fixedSize(horizontal: true, vertical: false)
                .layoutPriority(2)

            HStack(spacing: 2) {
                Button {
                    workspace.undo()
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .disabled(!workspace.canUndo)
                .opacity(workspace.canUndo ? 1 : 0.3)
                .help("撤销")
                .accessibilityLabel("撤销")

                Button {
                    workspace.redo()
                } label: {
                    Image(systemName: "arrow.uturn.forward")
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .disabled(!workspace.canRedo)
                .opacity(workspace.canRedo ? 1 : 0.3)
                .help("重做")
                .accessibilityLabel("重做")
            }
            .font(.system(size: 15, weight: .medium))

            moreMenu
        }
        .padding(.horizontal, 10)
        .frame(height: 54)
        .background {
            Color(uiColor: .secondarySystemGroupedBackground)
                .ignoresSafeArea(edges: .top)
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color(uiColor: .separator).opacity(0.5))
                .frame(height: 0.5)
        }
        .alert("重命名标签", isPresented: $isRenaming) {
            TextField("标签名称", text: $draftTitle)
            Button("取消", role: .cancel) {}
            Button("重命名") {
                workspace.renameActive(to: draftTitle)
            }
        } message: {
            Text("仅修改当前内存中的标签名称。")
        }
    }

    private var pageBadge: some View {
        WritingPageBadge(state: state)
    }

    private var moreMenu: some View {
        Menu {
            Button {
                draftTitle = workspace.activeDocument.title
                isRenaming = true
            } label: {
                Label("重命名", systemImage: "pencil")
            }

            Button {
                workspace.duplicateActiveTab()
            } label: {
                Label("拷贝副本", systemImage: "plus.square.on.square")
            }

            ShareLink(item: workspace.exportText) {
                Label("分享导出", systemImage: "square.and.arrow.up")
            }

            Button {
                openWindow(
                    id: "writing",
                    value: WritingWindowPayload(document: workspace.activeDocument)
                )
            } label: {
                Label("在分屏中打开", systemImage: "rectangle.split.2x1")
            }

            Divider()

            Button {
                sessionState.isActivePopoverPresented = false
                sessionState.isLayerPanelPresented = true
            } label: {
                Label("图层管理", systemImage: "square.3.layers.3d")
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 16, weight: .semibold))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .help("更多")
        .accessibilityLabel("更多")
    }
}

struct WritingPageBadge: View {
    @ObservedObject var state: DrawingState

    var body: some View {
        Text("P \(state.currentPage) / \(state.pageCount)")
            .font(.system(size: 12, weight: .medium, design: .monospaced))
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(minWidth: 58)
            .accessibilityLabel("第 \(state.currentPage) 页，共 \(state.pageCount) 页")
    }
}

private struct WritingTabStrip: View {
    @ObservedObject var workspace: WritingWorkspace
    @Binding var expandedTab: WritingTab?
    let onRename: (WritingTab) -> Void
    let onDuplicate: (WritingTab) -> Void
    let onMove: (WritingTab, Course) -> Void

    @State private var draggedTabID: UUID?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 7) {
                ForEach(workspace.tabs) { tab in
                    WritingTabChip(
                        tab: tab,
                        isSelected: tab.id == workspace.activeTabID,
                        canClose: workspace.tabs.count > 1,
                        onSelect: {
                            workspace.switchToTab(tab.id)
                        },
                        onClose: {
                            workspace.closeTab(tab.id)
                        },
                        onExpand: {
                            expandedTab = tab
                        },
                        onDragStart: {
                            draggedTabID = tab.id
                        }
                    )
                    .onDrop(
                        of: [.text],
                        delegate: WritingTabDropDelegate(
                            destinationID: tab.id,
                            workspace: workspace,
                            draggedTabID: $draggedTabID
                        )
                    )
                    .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                        content
                            .scaleEffect(phase.isIdentity ? 1 : 0.94)
                            .opacity(phase.isIdentity ? 1 : 0.62)
                    }
                }
            }
            .padding(.vertical, 7)
            .padding(.horizontal, 2)
        }
        .scrollIndicators(.hidden)
        .popover(item: $expandedTab, attachmentAnchor: .rect(.bounds), arrowEdge: .top) { tab in
            TabInfoPopover(
                tab: tab,
                onRename: {
                    expandedTab = nil
                    onRename(tab)
                },
                onDuplicate: {
                    expandedTab = nil
                    onDuplicate(tab)
                },
                onMove: { course in
                    expandedTab = nil
                    onMove(tab, course)
                }
            )
        }
    }
}

private struct WritingTabChip: View {
    let tab: WritingTab
    let isSelected: Bool
    let canClose: Bool
    let onSelect: () -> Void
    let onClose: () -> Void
    let onExpand: () -> Void
    let onDragStart: () -> Void

    var body: some View {
        HStack(spacing: 7) {
            Capsule()
                .fill(tab.document.color)
                .frame(width: 3, height: 21)

            Image(systemName: tab.document.symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(tab.document.color)

            Text(tab.document.title)
                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .frame(maxWidth: 170, alignment: .leading)

            Button(action: onExpand) {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 20, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("文件信息")

            if canClose {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.secondary)
                        .frame(width: 20, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("关闭标签")
            }
        }
        .padding(.horizontal, 11)
        .frame(height: 36)
        .background {
            Capsule()
                .fill(
                    isSelected
                        ? tab.document.color.opacity(0.13)
                        : Color.primary.opacity(0.035)
                )
        }
        .overlay {
            Capsule()
                .strokeBorder(
                    isSelected
                        ? tab.document.color.opacity(0.34)
                        : Color.primary.opacity(0.06),
                    lineWidth: 1
                )
        }
        .contentShape(Capsule())
        .onTapGesture(perform: onSelect)
        .onDrag {
            onDragStart()
            return makeDragProvider()
        } preview: {
            HStack(spacing: 7) {
                Capsule()
                    .fill(tab.document.color)
                    .frame(width: 3, height: 20)

                Text(tab.document.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .padding(.horizontal, 10)
                    .frame(height: 34)
                    .background(
                        Color(uiColor: .secondarySystemGroupedBackground),
                        in: Capsule()
                    )
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(tab.document.title)
        .accessibilityValue(isSelected ? "已选中" : "")
        .accessibilityAddTraits(.isButton)
    }

    private func makeDragProvider() -> NSItemProvider {
        let provider = NSItemProvider(object: tab.document.id as NSString)
        let activity = WritingActivity.make(document: tab.document)
        provider.registerObject(activity, visibility: .all)
        return provider
    }
}

private struct WritingTabDropDelegate: DropDelegate {
    let destinationID: UUID
    let workspace: WritingWorkspace
    @Binding var draggedTabID: UUID?

    func dropEntered(info: DropInfo) {
        guard let draggedTabID, draggedTabID != destinationID else { return }
        workspace.reorderTab(draggedTabID, before: destinationID)
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }

    func performDrop(info: DropInfo) -> Bool {
        draggedTabID = nil
        return true
    }
}

private struct TabInfoPopover: View {
    let tab: WritingTab
    let onRename: () -> Void
    let onDuplicate: () -> Void
    let onMove: (Course) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(tab.document.color.opacity(0.14))
                    .frame(width: 38, height: 46)
                    .overlay {
                        Image(systemName: tab.document.symbol)
                            .foregroundStyle(tab.document.color)
                    }

                VStack(alignment: .leading, spacing: 3) {
                    Text(tab.document.title)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(2)
                    Text(tab.document.courseName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            infoRow("类型", tab.document.kind.title)
            infoRow("页数", "\(tab.document.pageCount) 页")
            infoRow("来源", tab.sourceName ?? "Lumen Notes 本地文件")
            if let sourceSize = tab.sourceSize {
                infoRow(
                    "大小",
                    ByteCountFormatter.string(
                        fromByteCount: Int64(sourceSize),
                        countStyle: .file
                    )
                )
            }
            infoRow("文件 ID", tab.document.id)

            Divider()

            Button(action: onRename) {
                Label("重命名", systemImage: "pencil")
            }
            .buttonStyle(.plain)

            Button(action: onDuplicate) {
                Label("复制文件", systemImage: "plus.square.on.square")
            }
            .buttonStyle(.plain)

            Menu {
                ForEach(MockData.snapshot().courses) { course in
                    Button(course.name) {
                        onMove(course)
                    }
                }
            } label: {
                Label("移动到课程", systemImage: "folder")
            }
            .buttonStyle(.plain)
        }
        .font(.subheadline)
        .padding(16)
        .frame(width: 286)
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(title)
                .foregroundStyle(.secondary)
                .frame(width: 46, alignment: .leading)

            Text(value)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .truncationMode(.middle)

            Spacer(minLength: 0)
        }
        .font(.caption)
    }
}
