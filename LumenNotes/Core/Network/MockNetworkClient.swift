import Foundation

/// Deterministic local transport used by the Stage 5 Mock build.
/// It never opens a socket and returns the same shape as the CloudBase APIs.
struct MockNetworkClient: NetworkClient {
    // Four short hops keep the Apple and phone sign-in flows at one second
    // while a course refresh stays visibly asynchronous.
    private let latency: UInt64 = 250_000_000

    func perform(_ request: APIRequest) async throws -> Data {
        try await Task.sleep(nanoseconds: latency)

        if request.path.hasSuffix("/auth/v1/verification") {
            return Self.data(Self.verificationJSON)
        }
        if request.path.hasSuffix("/auth/v1/verification/verify") {
            return Self.data(Self.verifyJSON)
        }
        if request.path.hasSuffix("/auth/v1/provider/token") {
            return Self.data(Self.providerTokenJSON)
        }
        if request.path.hasSuffix("/auth/v1/signin/with/provider") {
            return Self.data(Self.tokenJSON)
        }
        if request.path.hasSuffix("/auth/v1/signin") {
            return Self.data(Self.tokenJSON)
        }
        if request.path.hasSuffix("/auth/v1/user/me") {
            return Self.data(Self.userJSON)
        }
        if request.path.hasSuffix("/lumen_profiles") {
            return Self.data(Self.profileJSON)
        }
        if request.path.hasSuffix("/lumen_courses") {
            return Self.data(Self.coursesJSON)
        }

        throw APIError.mockRoute(request.path)
    }

    private static func data(_ value: String) -> Data {
        Data(value.utf8)
    }

    private static let verificationJSON = """
    {
      "verification_id": "mock-verification-001",
      "is_user": true,
      "debug_code": "123456"
    }
    """

    private static let verifyJSON = """
    {
      "verification_token": "mock-verification-token"
    }
    """

    private static let tokenJSON = """
    {
      "access_token": "mock-access-token",
      "refresh_token": "mock-refresh-token",
      "sub": "mock-lumen-user"
    }
    """

    private static let providerTokenJSON = """
    {
      "provider_token": "mock-provider-token",
      "provider_profile": {
        "name": "Apple 用户",
        "sub": "mock-apple-user"
      }
    }
    """

    private static let userJSON = """
    {
      "sub": "mock-lumen-user",
      "name": "林见月",
      "phone_number": "+86 13800138000",
      "providers": [
        { "id": "apple" }
      ]
    }
    """

    private static let profileJSON = """
    [
      {
        "username": "林见月",
        "avatar_key": "avatar-2",
        "updated_at": "2026-12-11T12:00:00Z"
      }
    ]
    """

    private static let coursesJSON = """
    [
      {
        "id": "course-chemistry",
        "name": "无机化学 B",
        "teacher": "陈明远 教授",
        "color_key": "blue",
        "color_hex": "#3E7CB1",
        "source": "manual",
        "created_at": "2026-09-01T08:00:00Z",
        "updated_at": "2026-12-11T09:00:00Z"
      },
      {
        "id": "course-math",
        "name": "高等数学 A",
        "teacher": "李若彤 老师",
        "color_key": "orange",
        "color_hex": "#B06A3B",
        "source": "manual",
        "created_at": "2026-09-01T08:00:00Z",
        "updated_at": "2026-12-11T09:00:00Z"
      },
      {
        "id": "course-physics",
        "name": "大学物理",
        "teacher": "王启航 老师",
        "color_key": "green",
        "color_hex": "#557A63",
        "source": "manual",
        "created_at": "2026-09-01T08:00:00Z",
        "updated_at": "2026-12-11T09:00:00Z"
      },
      {
        "id": "course-english",
        "name": "学术英语",
        "teacher": "周以宁 老师",
        "color_key": "rose",
        "color_hex": "#9B6076",
        "source": "manual",
        "created_at": "2026-09-01T08:00:00Z",
        "updated_at": "2026-12-11T09:00:00Z"
      },
      {
        "id": "course-algorithms",
        "name": "数据结构与算法",
        "teacher": "顾行舟 老师",
        "color_key": "indigo",
        "color_hex": "#5B62A8",
        "source": "manual",
        "created_at": "2026-09-01T08:00:00Z",
        "updated_at": "2026-12-11T09:00:00Z"
      }
    ]
    """
}
