import Foundation

protocol NetworkClient {
    func perform(_ request: APIRequest) async throws -> Data
}

struct UnavailableNetworkClient: NetworkClient {
    func perform(_ request: APIRequest) async throws -> Data {
        throw APIError.invalidConfiguration
    }
}

struct AuthorizedNetworkClient: NetworkClient {
    let base: NetworkClient
    let tokenProvider: () -> String?

    func perform(_ request: APIRequest) async throws -> Data {
        var authorized = request

        authorized.headers["x-device-id"] = LumenDeviceIdentity.current

        if request.requiresAuth {
            guard let token = tokenProvider(), !token.isEmpty else {
                throw APIError.unauthorized
            }
            authorized.headers["Authorization"] = "Bearer \(token)"
        }

        return try await base.perform(authorized)
    }
}
