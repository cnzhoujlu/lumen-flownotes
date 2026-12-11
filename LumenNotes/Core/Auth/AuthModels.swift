import Foundation

enum AuthProvider: String, Codable, Sendable {
    case apple
    case phone

    var label: String {
        switch self {
        case .apple: return "Apple"
        case .phone: return "手机号"
        }
    }
}

struct AuthSession: Codable, Equatable, Sendable {
    var userID: String
    var phone: String
    var provider: AuthProvider
    var displayName: String?
    var createdAt: Date
    var isNewUser: Bool
    var loginMethod: String?

    var maskedPhone: String {
        guard phone.count >= 7 else { return phone }
        return "\(phone.prefix(3)) **** \(phone.suffix(4))"
    }
}

struct AuthTokens: Equatable, Sendable {
    var accessToken: String
    var refreshToken: String?
}

struct AuthLoginResult: Sendable {
    var session: AuthSession
    var tokens: AuthTokens
}

struct CloudProfile: Codable, Equatable, Sendable {
    var username: String
    var avatarKey: String
}

enum AuthError: LocalizedError {
    case invalidPhone
    case invalidCode
    case notConfigured
    case network
    case server(String)
    case appleCancelled
    case appleFailed(String)

    var errorDescription: String? {
        switch self {
        case .invalidPhone: return "请输入 11 位手机号"
        case .invalidCode: return "请输入 6 位验证码"
        case .notConfigured: return "账号服务尚未配置"
        case .network: return "网络不可用，请稍后重试"
        case .server(let message): return message
        case .appleCancelled: return "已取消 Apple 登录"
        case .appleFailed(let message): return message
        }
    }
}
