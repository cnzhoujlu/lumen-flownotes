import Foundation

struct APIConfiguration: Sendable {
    enum Mode: String, Sendable {
        case mock
        case live
    }

    let mode: Mode
    let baseURL: URL?
    let requestTimeout: TimeInterval
    let resourceTimeout: TimeInterval

    var isMock: Bool { mode == .mock }

    static var current: APIConfiguration {
        let bundle = Bundle.main
        let modeValue = string(for: "LumenAPIMode", in: bundle) ?? ""
        let mode = Mode(rawValue: modeValue.lowercased()) ?? .mock

        let baseValue = string(for: "LumenAPIBaseURL", in: bundle) ?? ""
        let baseURL = (baseValue.hasPrefix("http://") || baseValue.hasPrefix("https://"))
            ? URL(string: baseValue)
            : nil

        let requestTimeout = double(for: "LumenAPIRequestTimeout", in: bundle) ?? 20
        let resourceTimeout = double(for: "LumenAPIResourceTimeout", in: bundle) ?? 40

        return APIConfiguration(
            mode: mode,
            baseURL: baseURL,
            requestTimeout: requestTimeout,
            resourceTimeout: resourceTimeout
        )
    }

    private static func string(for key: String, in bundle: Bundle) -> String? {
        guard let value = bundle.object(forInfoDictionaryKey: key) as? String else {
            return nil
        }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.hasPrefix("$") else {
            return nil
        }
        return trimmed
    }

    private static func double(for key: String, in bundle: Bundle) -> TimeInterval? {
        guard let value = bundle.object(forInfoDictionaryKey: key) as? String else {
            return nil
        }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.hasPrefix("$"), let parsed = TimeInterval(trimmed) else {
            return nil
        }
        return parsed
    }
}

enum NetworkClientFactory {
    static func make(configuration: APIConfiguration = .current) -> NetworkClient {
        let tokenProvider: () -> String? = { TokenManager.accessToken() }

        switch configuration.mode {
        case .mock:
            return AuthorizedNetworkClient(
                base: MockNetworkClient(),
                tokenProvider: tokenProvider
            )
        case .live:
            guard let baseURL = configuration.baseURL else {
                return UnavailableNetworkClient()
            }
            return AuthorizedNetworkClient(
                base: URLSessionNetworkClient(
                    baseURL: baseURL,
                    requestTimeout: configuration.requestTimeout,
                    resourceTimeout: configuration.resourceTimeout
                ),
                tokenProvider: tokenProvider
            )
        }
    }
}
