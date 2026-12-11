import Foundation

protocol AuthAPI {
    func requestCode(phone: String) async throws -> String?
    func signIn(phone: String, code: String) async throws -> AuthLoginResult
    func signInWithApple(identityToken: String, displayName: String?) async throws -> AuthLoginResult
}

protocol ProfileAPI {
    func fetchProfile() async throws -> CloudProfile
}

actor CloudAuthAPI: AuthAPI {
    private let client: NetworkClient
    private var pendingVerificationID: String?
    private var pendingPhone: String?
    private var pendingIsUser = false

    init(client: NetworkClient) {
        self.client = client
    }

    func requestCode(phone: String) async throws -> String? {
        guard AuthValidation.isValidPhone(phone) else { throw AuthError.invalidPhone }

        let body = try JSONCoding.body([
            "phone_number": "+86 \(phone)",
            "target": "ANY"
        ])
        let data = try await client.perform(
            .post("auth/v1/verification", body: body)
        )
        let response = try decode(VerificationDTO.self, from: data)

        pendingVerificationID = response.verificationId
        pendingPhone = phone
        pendingIsUser = response.isUser ?? false
        return response.debugCode
    }

    func signIn(phone: String, code: String) async throws -> AuthLoginResult {
        guard AuthValidation.isValidPhone(phone) else { throw AuthError.invalidPhone }
        guard code.count == 6 else { throw AuthError.invalidCode }
        guard let verificationID = pendingVerificationID,
              pendingPhone == phone else {
            throw AuthError.server("验证码已过期，请重新获取")
        }

        let verifyBody = try JSONCoding.body([
            "verification_id": verificationID,
            "verification_code": code
        ])
        let verifyData = try await client.perform(
            .post("auth/v1/verification/verify", body: verifyBody)
        )
        let verify = try decode(VerifyDTO.self, from: verifyData)

        let signInBody = try JSONCoding.body([
            "verification_token": verify.verificationToken
        ])
        let tokens = try await tokens(for: signInBody)

        let user: CloudUserDTO
        do {
            user = try await currentUser()
        } catch {
            TokenManager.clear()
            throw error
        }

        pendingVerificationID = nil
        pendingPhone = nil

        return AuthLoginResult(
            session: makeSession(
                user: user,
                tokens: tokens,
                provider: .phone,
                fallbackPhone: phone,
                isNewUser: !pendingIsUser
            ),
            tokens: tokens
        )
    }

    func signInWithApple(identityToken: String, displayName: String?) async throws -> AuthLoginResult {
        guard !identityToken.isEmpty else {
            throw AuthError.appleFailed("没有拿到 Apple 身份令牌")
        }

        let providerBody = try JSONCoding.body([
            "provider_id": "apple",
            "provider_id_token": identityToken
        ])
        let providerData = try await client.perform(
            .post("auth/v1/provider/token", body: providerBody)
        )
        let provider = try decode(ProviderTokenDTO.self, from: providerData)

        let signInBody = try JSONCoding.body([
            "provider_token": provider.providerToken,
            "sync_profile": true
        ])
        let tokens = try await tokens(for: signInBody)

        let user: CloudUserDTO
        do {
            user = try await currentUser()
        } catch {
            TokenManager.clear()
            throw error
        }

        let name = user.name ?? provider.providerProfile?.name ?? displayName
        return AuthLoginResult(
            session: AuthSession(
                userID: tokens.sub ?? user.sub ?? provider.providerProfile?.sub ?? "apple-user",
                phone: Self.normalizedPhone(user.phoneNumber ?? ""),
                provider: .apple,
                displayName: name,
                createdAt: .now,
                isNewUser: false,
                loginMethod: "apple"
            ),
            tokens: tokens
        )
    }

    private func tokens(for signInBody: Data) async throws -> AuthTokens {
        let data = try await client.perform(
            .post("auth/v1/signin", body: signInBody)
        )
        let response = try decode(TokenDTO.self, from: data)
        let tokens = AuthTokens(
            accessToken: response.accessToken,
            refreshToken: response.refreshToken
        )

        // `/me` is authenticated and the usual token provider reads Keychain,
        // so persist before the profile call; AuthStore persists again on success.
        TokenManager.save(tokens)
        return tokens
    }

    private func currentUser() async throws -> CloudUserDTO {
        let data = try await client.perform(
            .get("auth/v1/user/me", requiresAuth: true)
        )
        return try decode(CloudUserDTO.self, from: data)
    }

    private func makeSession(
        user: CloudUserDTO,
        tokens: AuthTokens,
        provider: AuthProvider,
        fallbackPhone: String,
        isNewUser: Bool
    ) -> AuthSession {
        AuthSession(
            userID: tokens.sub ?? user.sub ?? fallbackPhone,
            phone: Self.normalizedPhone(user.phoneNumber ?? fallbackPhone),
            provider: provider,
            displayName: user.name,
            createdAt: .now,
            isNewUser: isNewUser,
            loginMethod: provider.rawValue
        )
    }

    private func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try JSONCoding.decoder().decode(type, from: data)
        } catch {
            throw APIError.decoding("账号服务返回了无法识别的数据")
        }
    }

    private static func normalizedPhone(_ raw: String) -> String {
        raw.replacingOccurrences(of: "+86 ", with: "")
            .replacingOccurrences(of: "+86", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

struct CloudProfileAPI: ProfileAPI {
    let client: NetworkClient

    func fetchProfile() async throws -> CloudProfile {
        let data = try await client.perform(
            .get(
                "v1/rdb/rest/lumen_profiles",
                queryItems: [URLQueryItem(name: "select", value: "*")],
                requiresAuth: true
            )
        )

        do {
            let rows = try JSONCoding.decoder().decode([CloudProfile].self, from: data)
            guard let profile = rows.first else {
                throw APIError.server(status: 404, message: "账户资料尚未创建")
            }
            return profile
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.decoding("账户资料格式无法识别")
        }
    }
}
