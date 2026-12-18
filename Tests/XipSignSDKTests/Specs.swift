import Foundation
import Testing

@testable import XipSignSDK

/// Every spec that gives the stand-in an answer is in this suite, one at a time: what the stand-in
/// sees is one spec's.
@Suite(.serialized)
struct Specs {
    /// A client of the stand-in, in an environment that names no proxy unless the spec gives one.
    static func client(
        key: String = Answers.key,
        baseURL: URL? = nil,
        timeout: TimeInterval = 5,
        environment: @escaping @Sendable (String) -> String? = { _ in nil }
    ) throws -> XipSignClient {
        try XipSignClient(
            apiKey: key, baseURL: baseURL, timeout: timeout, standIn: [StandIn.self], environment: environment
        )
    }

    /// What a call throws where it fails, or nil where it goes through.
    static func failure<Answer>(of call: () async throws -> Answer) async -> ErrorResponse? {
        do {
            _ = try await call()
            return nil
        } catch {
            return error as? ErrorResponse
        }
    }

    static func dumped(_ value: Any) -> String {
        var text = ""
        dump(value, to: &text)
        return text
    }
}
