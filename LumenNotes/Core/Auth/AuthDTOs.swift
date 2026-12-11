import Foundation

struct VerificationDTO: Decodable {
    let verificationId: String
    let isUser: Bool?
    let debugCode: String?
}

struct VerifyDTO: Decodable {
    let verificationToken: String
}

struct TokenDTO: Decodable {
    let accessToken: String
    let refreshToken: String?
    let sub: String?
}

struct ProviderTokenDTO: Decodable {
    struct Profile: Decodable {
        let name: String?
        let sub: String?
    }

    let providerToken: String
    let providerProfile: Profile?
}

struct CloudUserDTO: Decodable {
    struct Provider: Decodable {
        let id: String
    }

    let sub: String?
    let name: String?
    let phoneNumber: String?
    let providers: [Provider]?
}
