import Foundation

public struct SigningSession: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var envelopeId: String
    public private(set) var recipientId: String
    public private(set) var origin: String
    public private(set) var embedUrl: String?
    public private(set) var expiresAt: Date

    public init(id: String, envelopeId: String, recipientId: String, origin: String, embedUrl: String?, expiresAt: Date) {
        self.id = id
        self.envelopeId = envelopeId
        self.recipientId = recipientId
        self.origin = origin
        self.embedUrl = embedUrl
        self.expiresAt = expiresAt
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case envelopeId = "envelope_id"
        case recipientId = "recipient_id"
        case origin
        case embedUrl = "embed_url"
        case expiresAt = "expires_at"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(envelopeId, forKey: .envelopeId)
        try container.encode(recipientId, forKey: .recipientId)
        try container.encode(origin, forKey: .origin)
        try container.encode(embedUrl, forKey: .embedUrl)
        try container.encode(expiresAt, forKey: .expiresAt)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension SigningSession: Identifiable {}
