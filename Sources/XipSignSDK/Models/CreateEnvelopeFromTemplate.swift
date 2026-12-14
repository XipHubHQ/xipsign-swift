import Foundation

public struct CreateEnvelopeFromTemplate: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var title: String
    public private(set) var recipients: [CreateEnvelopeFromTemplateRecipientsInner]
    public private(set) var expiresAt: Date

    public init(title: String, recipients: [CreateEnvelopeFromTemplateRecipientsInner], expiresAt: Date) {
        self.title = title
        self.recipients = recipients
        self.expiresAt = expiresAt
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case title
        case recipients
        case expiresAt = "expires_at"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(title, forKey: .title)
        try container.encode(recipients, forKey: .recipients)
        try container.encode(expiresAt, forKey: .expiresAt)
    }
}

