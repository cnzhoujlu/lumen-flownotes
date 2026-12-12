import Foundation

enum SamplePDFLibrary {
    struct Item: Identifiable, Hashable {
        let id: String
        let title: String
        let subtitle: String
        let resource: String
    }

    static let items: [Item] = [
        Item(
            id: "linear-algebra-lecture",
            title: "线性代数讲义",
            subtitle: "3 页 · 课堂笔记",
            resource: "linear-algebra-lecture"
        ),
        Item(
            id: "organic-chemistry-notes",
            title: "有机化学复习",
            subtitle: "3 页 · 反应机理",
            resource: "organic-chemistry-notes"
        ),
        Item(
            id: "weekly-study-planner",
            title: "每周学习计划",
            subtitle: "2 页 · 可打印模板",
            resource: "weekly-study-planner"
        )
    ]

    static func data(for item: Item) -> Data? {
        guard let url = Bundle.main.url(forResource: item.resource, withExtension: "pdf") else {
            return nil
        }
        return try? Data(contentsOf: url)
    }
}
