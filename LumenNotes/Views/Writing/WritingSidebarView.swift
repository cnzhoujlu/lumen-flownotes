import PencilKit
import SwiftUI
import UIKit

struct WritingSidebarView: View {
    enum Mode: String, CaseIterable, Identifiable, Hashable {
        case files
        case course

        var id: String { rawValue }
        var title: String { self == .files ? "文件" : "课程" }
    }

    @ObservedObject var workspace: WritingWorkspace
    @ObservedObject var state: DrawingState
    let onClose: () -> Void

    @State private var mode: Mode = .files
    @State private var isSampleDeckPresented = false

    private var courses: [Course] {
        MockData.snapshot().courses
    }

    private var activeTab: WritingTab {
        workspace.tabs.first { $0.id == workspace.activeTabID } ?? workspace.tabs[0]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()

            switch mode {
            case .files:
                pageBrowser
            case .course:
                courseBrowser
            }
        }
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(Color(uiColor: .separator).opacity(0.5))
                .frame(width: 0.5)
        }
        .frame(width: 292)
        .frame(maxHeight: .infinity)
        .sheet(isPresented: $isSampleDeckPresented) {
            if let url = SamplePPTXLibrary.url {
                VStack(spacing: 0) {
                    QuickLookPreview(url: url)

                    Text("PPT 为只读预览；导出 PDF 后可在画布上书写。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(Color(uiColor: .secondarySystemGroupedBackground))
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("页面")
                        .font(.headline)
                    Text(workspace.activeDocument.title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .frame(width: 32, height: 32)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("关闭侧边栏")
            }

            Picker("浏览方式", selection: $mode) {
                ForEach(Mode.allCases) { item in
                    Text(item.title).tag(item)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(14)
    }

    private var pageBrowser: some View {
        ScrollView {
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 92), spacing: 10)],
                spacing: 12
            ) {
                ForEach(1...max(1, activeTab.document.pageCount), id: \.self) { page in
                    Button {
                        workspace.setPage(page)
                    } label: {
                        VStack(spacing: 5) {
                            PageThumbnail(
                                content: activeTab.pages[page],
                                pageNumber: page,
                                pdfData: activeTab.backgroundPDFData
                            )

                            Text("第 \(page) 页")
                                .font(.caption2)
                                .foregroundStyle(
                                    page == state.currentPage ? .primary : .secondary
                                )
                                .lineLimit(1)
                        }
                        .padding(5)
                        .background(
                            page == state.currentPage
                                ? workspace.activeDocument.color.opacity(0.12)
                                : Color.clear,
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("打开第 \(page) 页")
                }
            }
            .padding(12)
        }
    }

    private var courseBrowser: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 8) {
                if courses.isEmpty {
                    Text("当前没有课程。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.top, 20)
                } else {
                    ForEach(courses) { course in
                        HStack(spacing: 8) {
                            Image(systemName: "folder")
                            Text(course.name)
                                .font(.subheadline.weight(.semibold))
                            Spacer(minLength: 4)
                            Text("\(MockWritingLibrary.documents(for: course).count)")
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        .foregroundStyle(course.color)
                        .padding(.top, 6)
                        .padding(.bottom, 3)

                        ForEach(MockWritingLibrary.documents(for: course)) { document in
                            courseRow(document)
                        }
                    }
                }

                Divider()
                    .padding(.vertical, 4)

                Text("示例文件")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)

                ForEach(SamplePDFLibrary.items) { item in
                    Button {
                        guard let data = SamplePDFLibrary.data(for: item) else { return }
                        workspace.importPDF(data: data, title: item.title)
                        onClose()
                    } label: {
                        HStack(spacing: 10) {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color.red.opacity(0.10))
                                .frame(width: 38, height: 46)
                                .overlay {
                                    Image(systemName: "doc.richtext")
                                        .foregroundStyle(Color.red.opacity(0.72))
                                }

                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.title)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                                Text(item.subtitle)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer(minLength: 4)
                        }
                        .padding(8)
                        .background(
                            Color.primary.opacity(0.03),
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    isSampleDeckPresented = true
                } label: {
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.orange.opacity(0.12))
                            .frame(width: 38, height: 46)
                            .overlay {
                                Image(systemName: "rectangle.on.rectangle")
                                    .foregroundStyle(Color.orange.opacity(0.82))
                            }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(SamplePPTXLibrary.title)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                            Text(SamplePPTXLibrary.subtitle)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 4)
                    }
                    .padding(8)
                    .background(
                        Color.primary.opacity(0.03),
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(12)
        }
    }

    private func courseRow(_ document: WritingDocument) -> some View {
        Button {
            workspace.openDocument(document, page: document.initialPage)
            onClose()
        } label: {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(document.color.opacity(0.14))
                    .frame(width: 38, height: 46)
                    .overlay {
                        Image(systemName: document.symbol)
                            .foregroundStyle(document.color)
                    }

                VStack(alignment: .leading, spacing: 3) {
                    Text(document.title)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.primary)
                        .lineLimit(2)

                    Text("\(document.pageCount) 页")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 4)

                if workspace.tabs.contains(where: { $0.document.id == document.id }) {
                    Circle()
                        .fill(document.color)
                        .frame(width: 6, height: 6)
                }
            }
            .padding(8)
            .background(
                workspace.activeDocument.id == document.id
                    ? document.color.opacity(0.10)
                    : Color.clear,
                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct PageThumbnail: View {
    let content: WritingPageContent?
    let pageNumber: Int
    let pdfData: Data?

    private let reference = CGRect(x: 0, y: 0, width: 1024, height: 768)

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color.white)

            if let pdfData {
                PDFPageThumbnail(data: pdfData, page: pageNumber)
                    .padding(2)
            } else if let drawing = content?.drawing, !drawing.strokes.isEmpty {
                Image(uiImage: drawing.image(from: reference, scale: 0.12))
                    .resizable()
                    .scaledToFit()
                    .padding(3)
            } else {
                Text("\(pageNumber)")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(Color.black.opacity(0.28))
            }

            if let content, !content.objects.isEmpty {
                GeometryReader { proxy in
                    let scale = proxy.size.width / 1024
                    ForEach(content.objects) { object in
                        CanvasObjectView(
                            object: object,
                            isEditingText: false,
                            zoomScale: 1,
                            onSelect: {},
                            onUpdate: { _ in },
                            onCommit: {},
                            onTextChange: { _ in },
                            onEndTextEditing: {}
                        )
                        .scaleEffect(scale)
                        .position(
                            x: object.center.x * scale,
                            y: object.center.y * scale
                        )
                    }
                }
                .allowsHitTesting(false)
            }
        }
        .aspectRatio(4.0 / 3.0, contentMode: .fit)
        .overlay {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .strokeBorder(Color.black.opacity(0.10), lineWidth: 0.5)
        }
    }
}
