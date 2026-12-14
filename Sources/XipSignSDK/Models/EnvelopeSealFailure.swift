import Foundation

public struct EnvelopeSealFailure: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var code: String
    public private(set) var failedAt: Date

    public init(code: String, failedAt: Date) {
        self.code = code
        self.failedAt = failedAt
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case code
        case failedAt = "failed_at"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(code, forKey: .code)
        try container.encode(failedAt, forKey: .failedAt)
    }
}

