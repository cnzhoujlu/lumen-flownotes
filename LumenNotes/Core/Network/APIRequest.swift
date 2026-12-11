import Foundation

struct APIRequest: Sendable {
    let method: HTTPMethod
    let path: String
    var queryItems: [URLQueryItem]
    var headers: [String: String]
    var body: Data?
    var requiresAuth: Bool

    init(
        method: HTTPMethod,
        path: String,
        queryItems: [URLQueryItem] = [],
        headers: [String: String] = [:],
        body: Data? = nil,
        requiresAuth: Bool = false
    ) {
        self.method = method
        self.path = path.hasPrefix("/") ? path : "/" + path
        self.queryItems = queryItems
        self.headers = headers
        self.body = body
        self.requiresAuth = requiresAuth
    }

    static func get(
        _ path: String,
        queryItems: [URLQueryItem] = [],
        requiresAuth: Bool = true
    ) -> APIRequest {
        APIRequest(
            method: .get,
            path: path,
            queryItems: queryItems,
            requiresAuth: requiresAuth
        )
    }

    static func post(
        _ path: String,
        body: Data? = nil,
        requiresAuth: Bool = false
    ) -> APIRequest {
        APIRequest(
            method: .post,
            path: path,
            headers: ["Content-Type": "application/json"],
            body: body,
            requiresAuth: requiresAuth
        )
    }
}
