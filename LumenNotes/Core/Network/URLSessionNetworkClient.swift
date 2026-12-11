import Foundation

struct URLSessionNetworkClient: NetworkClient {
    let baseURL: URL
    let requestTimeout: TimeInterval
    let resourceTimeout: TimeInterval

    func perform(_ request: APIRequest) async throws -> Data {
        let url = try makeURL(for: request)

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method.rawValue
        urlRequest.timeoutInterval = requestTimeout
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
        for (key, value) in request.headers {
            urlRequest.setValue(value, forHTTPHeaderField: key)
        }
        urlRequest.httpBody = request.body

        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = requestTimeout
        configuration.timeoutIntervalForResource = resourceTimeout
        let session = URLSession(configuration: configuration)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch {
            throw APIError.transport("网络不可用，请稍后重试")
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.transport("网络响应无效")
        }
        guard (200..<300).contains(http.statusCode) else {
            if http.statusCode == 401 {
                throw APIError.unauthorized
            }
            throw APIError.server(
                status: http.statusCode,
                message: Self.message(from: data, status: http.statusCode)
            )
        }

        return data
    }

    private func makeURL(for request: APIRequest) throws -> URL {
        var url = baseURL
        for component in request.path.split(separator: "/") {
            url.appendPathComponent(String(component))
        }

        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            throw APIError.invalidURL
        }
        if !request.queryItems.isEmpty {
            components.queryItems = request.queryItems
        }
        guard let finalURL = components.url else {
            throw APIError.invalidURL
        }
        return finalURL
    }

    private static func message(from data: Data, status: Int) -> String {
        if let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            for key in ["message", "error_description", "error", "details"] {
                if let value = object[key] as? String, !value.isEmpty {
                    return value
                }
            }
        }
        return "请求失败（HTTP \(status)）"
    }
}
