import Foundation

public struct SigningRequestDocumentsInnerLink: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var url: String
    public private(set) var expiresAt: Date

    public init(url: String, expiresAt: Date) {
        self.url = url
        self.expiresAt = expiresAt
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case url
        case expiresAt = "expires_at"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(url, forKey: .url)
        try container.encode(expiresAt, forKey: .expiresAt)
    }
}

