import Foundation
import Observation

@MainActor
@Observable
final class AuthStore {
    private(set) var session: AuthSession?
    private(set) var profile: CloudProfile?
    private(set) var isBusy = false
    private(set) var debugCode: String?
    var errorMessage: String?
    var isLoginPresented = false

    private let authAPI: AuthAPI
    private let profileAPI: ProfileAPI
    private let defaults: UserDefaults
    private let sessionKey = "lumenotes.auth.session"

    init(
        client: NetworkClient = NetworkClientFactory.make(),
        defaults: UserDefaults = .standard
    ) {
        self.authAPI = CloudAuthAPI(client: client)
        self.profileAPI = CloudProfileAPI(client: client)
        self.defaults = defaults

        if let data = defaults.data(forKey: sessionKey),
           let saved = try? JSONDecoder().decode(AuthSession.self, from: data),
           TokenManager.accessToken() != nil {
            session = saved
            Task { [weak self] in
                await self?.loadProfileOnLaunch()
            }
        } else {
            session = nil
            defaults.removeObject(forKey: sessionKey)
        }
    }

    var isSignedIn: Bool {
        session != nil && TokenManager.accessToken() != nil
    }

    var displayProfile: UserProfile {
        UserProfile(
            name: profile?.username ?? session?.displayName ?? "Lumen 用户",
            email: "",
            plan: "Lumen 账户",
            avatarKey: profile?.avatarKey
        )
    }

    func requestCode(phone: String) async {
        guard !isBusy else { return }
        errorMessage = nil

        guard AuthValidation.isValidPhone(phone) else {
            errorMessage = AuthError.invalidPhone.errorDescription
            return
        }

        isBusy = true
        defer { isBusy = false }
        do {
            debugCode = try await authAPI.requestCode(phone: phone)
        } catch {
            errorMessage = message(for: error)
        }
    }

    @discardableResult
    func signIn(phone: String, code: String) async -> Bool {
        guard !isBusy else { return false }
        errorMessage = nil

        guard AuthValidation.isValidPhone(phone) else {
            errorMessage = AuthError.invalidPhone.errorDescription
            return false
        }
        guard code.count == 6 else {
            errorMessage = AuthError.invalidCode.errorDescription
            return false
        }

        isBusy = true
        defer { isBusy = false }
        do {
            let result = try await authAPI.signIn(phone: phone, code: code)
            return await finalize(result)
        } catch {
            errorMessage = message(for: error)
            return false
        }
    }

    @discardableResult
    func signInWithApple() async -> Bool {
        guard !isBusy else { return false }
        errorMessage = nil
        isBusy = true
        defer { isBusy = false }

        do {
            if APIConfiguration.current.isMock {
                return try await authenticateApple(
                    identityToken: "mock-apple-identity-token",
                    displayName: "Apple 用户"
                )
            }

            let credential = try await AppleSignInService.shared.requestCredential()
            return try await authenticateApple(
                identityToken: credential.identityToken,
                displayName: credential.displayName
            )
        } catch {
            errorMessage = message(for: error)
            return false
        }
    }

    func signOut() {
        TokenManager.clear()
        session = nil
        profile = nil
        debugCode = nil
        errorMessage = nil
        isLoginPresented = false
        defaults.removeObject(forKey: sessionKey)
    }

    func handleUnauthorized() {
        TokenManager.clear()
        session = nil
        profile = nil
        isLoginPresented = true
        errorMessage = "登录已过期，请重新登录"
        defaults.removeObject(forKey: sessionKey)
    }

    func clearError() {
        errorMessage = nil
    }

    private func loadProfileOnLaunch() async {
        let fetched = try? await profileAPI.fetchProfile()
        if session != nil {
            profile = fetched
        }
    }

    private func authenticateApple(
        identityToken: String,
        displayName: String?
    ) async throws -> Bool {
        let result = try await authAPI.signInWithApple(
            identityToken: identityToken,
            displayName: displayName
        )
        return await finalize(result)
    }

    private func finalize(_ result: AuthLoginResult) async -> Bool {
        TokenManager.save(result.tokens)
        session = result.session
        profile = try? await profileAPI.fetchProfile()
        persist()
        debugCode = nil
        errorMessage = nil
        isLoginPresented = false
        return true
    }

    private func persist() {
        guard let session,
              let data = try? JSONEncoder().encode(session) else { return }
        defaults.set(data, forKey: sessionKey)
    }

    private func message(for error: Error) -> String {
        (error as? LocalizedError)?.errorDescription ?? "操作失败，请稍后重试"
    }
}
