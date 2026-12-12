import Foundation

enum SamplePPTXLibrary {
    static let title = "细胞结构示例"
    static let subtitle = "4 页 · PPT 只读预览"

    static var url: URL? {
        Bundle.main.url(
            forResource: "cell-structure-slides",
            withExtension: "pptx"
        )
    }
}
