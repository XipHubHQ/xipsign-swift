import Foundation

public struct SealedCopyDownload: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var sizeBytes: Int64
    public private(set) var sha256: String
    public private(set) var sealedAt: Date
    public private(set) var url: String
    public private(set) var expiresAt: Date

    public init(sizeBytes: Int64, sha256: String, sealedAt: Date, url: String, expiresAt: Date) {
        self.sizeBytes = sizeBytes
        self.sha256 = sha256
        self.sealedAt = sealedAt
        self.url = url
        self.expiresAt = expiresAt
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case sizeBytes = "size_bytes"
        case sha256
        case sealedAt = "sealed_at"
        case url
        case expiresAt = "expires_at"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(sizeBytes, forKey: .sizeBytes)
        try container.encode(sha256, forKey: .sha256)
        try container.encode(sealedAt, forKey: .sealedAt)
        try container.encode(url, forKey: .url)
        try container.encode(expiresAt, forKey: .expiresAt)
    }
}

