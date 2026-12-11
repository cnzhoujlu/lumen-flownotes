import SwiftUI

struct AboutLumenView: View {
    private var versionText: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    var body: some View {
        Form {
            Section {
                HStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color(hex: "#3F5FD8"))

                        Image(systemName: "sun.max.fill")
                            .font(.system(size: 26, weight: .medium))
                            .foregroundStyle(Color(hex: "#E9EEFF"))
                    }
                    .frame(width: 72, height: 72)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Lumen Notes")
                            .font(.title3.weight(.semibold))

                        Text("专注书写、课堂记忆与复习。")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 6)
            }

            Section("版本") {
                LabeledContent("版本号") {
                    Text(versionText)
                        .foregroundStyle(.secondary)
                }

                LabeledContent("Bundle ID") {
                    Text("com.cnzhou.lumenotes")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                LabeledContent("开发者") {
                    Text("Lumen Labs")
                        .foregroundStyle(.secondary)
                }
            }

            Section("开源与致谢") {
                Text("Lumen Notes 使用 Apple SwiftUI、PencilKit 与系统 SF Symbols 构建。当前版本没有引入第三方运行时依赖。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Section {
                Link("使用教程", destination: URL(string: "https://lumen-notes.example.com/guide")!)
                Link("隐私政策", destination: URL(string: "https://lumen-notes.example.com/privacy")!)
                Link("服务条款", destination: URL(string: "https://lumen-notes.example.com/terms")!)
            } footer: {
                Text("外部链接由系统浏览器打开，不在 App 内发起网络请求。")
            }
        }
        .scrollContentBackground(.hidden)
        .navigationTitle("关于 Lumen Notes")
        .navigationBarTitleDisplayMode(.inline)
        .lumenPageBackground()
    }
}
