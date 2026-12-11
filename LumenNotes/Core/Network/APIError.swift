import Foundation

enum APIError: LocalizedError {
    case invalidConfiguration
    case invalidURL
    case transport(String)
    case unauthorized
    case server(status: Int, message: String)
    case decoding(String)
    case mockRoute(String)

    var errorDescription: String? {
        switch self {
        case .invalidConfiguration:
            return "网络配置缺失，当前仅可使用演示模式"
        case .invalidURL:
            return "请求地址无效"
        case .transport(let message):
            return message
        case .unauthorized:
            return "登录已过期，请重新登录"
        case .server(_, let message):
            return message
        case .decoding:
            return "服务返回了无法识别的数据"
        case .mockRoute:
            return "演示接口不存在"
        }
    }
}
