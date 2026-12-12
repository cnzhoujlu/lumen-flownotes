import PDFKit
import SwiftUI
import UIKit

enum PDFPageImageRenderer {
    static func image(data: Data, page: Int, size: CGSize) -> UIImage? {
        guard let document = PDFDocument(data: data),
              let pdfPage = document.page(at: max(0, page - 1))
        else { return nil }
        return pdfPage.thumbnail(of: size, for: .cropBox)
    }
}

struct PDFPageBackgroundView: View {
    let data: Data
    let page: Int

    @State private var image: UIImage?

    var body: some View {
        ZStack {
            Color.white

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            }
        }
        .task(id: page) {
            let rendered = PDFPageImageRenderer.image(
                data: data,
                page: page,
                size: CGSize(width: 1800, height: 2400)
            )
            await MainActor.run {
                image = rendered
            }
        }
    }
}

struct PDFPageThumbnail: View {
    let data: Data
    let page: Int

    @State private var image: UIImage?

    var body: some View {
        ZStack {
            Color.white

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: "doc.richtext")
                    .foregroundStyle(Color.black.opacity(0.20))
            }
        }
        .task(id: page) {
            let rendered = PDFPageImageRenderer.image(
                data: data,
                page: page,
                size: CGSize(width: 260, height: 340)
            )
            await MainActor.run {
                image = rendered
            }
        }
    }
}
