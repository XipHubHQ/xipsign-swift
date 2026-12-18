import Foundation

public struct EnvelopeCreated: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var status: String
    public private(set) var routing: String
    public private(set) var expiresAt: Date
    public private(set) var documents: [EnvelopeCreatedDocumentsInner]
    public private(set) var recipients: [EnvelopeCreatedRecipientsInner]

    public init(id: String, status: String, routing: String, expiresAt: Date, documents: [EnvelopeCreatedDocumentsInner], recipients: [EnvelopeCreatedRecipientsInner]) {
        self.id = id
        self.status = status
        self.routing = routing
        self.expiresAt = expiresAt
        self.documents = documents
        self.recipients = recipients
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case status
        case routing
        case expiresAt = "expires_at"
        case documents
        case recipients
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(status, forKey: .status)
        try container.encode(routing, forKey: .routing)
        try container.encode(expiresAt, forKey: .expiresAt)
        try container.encode(documents, forKey: .documents)
        try container.encode(recipients, forKey: .recipients)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension EnvelopeCreated: Identifiable {}
