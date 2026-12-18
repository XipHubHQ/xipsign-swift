import Foundation

public struct CreateEnvelope: Sendable, Codable, ParameterConvertible, Hashable {

    public enum Routing: String, Sendable, Codable, CaseIterable {
        case inOrder = "in_order"
        case atOnce = "at_once"
    }
    public private(set) var title: String
    public private(set) var documents: [CreateEnvelopeDocumentsInner]
    public private(set) var recipients: [CreateEnvelopeRecipientsInner]
    public private(set) var routing: Routing? = .inOrder
    public private(set) var fields: [CreateEnvelopeFieldsInner]?
    public private(set) var expiresAt: Date

    public init(title: String, documents: [CreateEnvelopeDocumentsInner], recipients: [CreateEnvelopeRecipientsInner], routing: Routing? = .inOrder, fields: [CreateEnvelopeFieldsInner]? = nil, expiresAt: Date) {
        self.title = title
        self.documents = documents
        self.recipients = recipients
        self.routing = routing
        self.fields = fields
        self.expiresAt = expiresAt
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case title
        case documents
        case recipients
        case routing
        case fields
        case expiresAt = "expires_at"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(title, forKey: .title)
        try container.encode(documents, forKey: .documents)
        try container.encode(recipients, forKey: .recipients)
        try container.encodeIfPresent(routing, forKey: .routing)
        try container.encodeIfPresent(fields, forKey: .fields)
        try container.encode(expiresAt, forKey: .expiresAt)
    }
}

