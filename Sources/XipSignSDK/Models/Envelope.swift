import Foundation

public struct Envelope: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var title: String
    public private(set) var status: String
    public private(set) var sealFailure: EnvelopeSealFailure?
    public private(set) var sealedCopy: EnvelopeSealedCopy?
    public private(set) var routing: String
    public private(set) var createdAt: Date
    public private(set) var expiresAt: Date
    public private(set) var documents: [EnvelopeDocumentsInner]
    public private(set) var recipients: [EnvelopeRecipientsInner]
    /** The recipient a recipient.signed, recipient.approved or recipient.handed_off event is about: nil in every other event and in an answer of a call. */
    public private(set) var recipientId: String?

    public init(id: String, title: String, status: String, sealFailure: EnvelopeSealFailure?, sealedCopy: EnvelopeSealedCopy?, routing: String, createdAt: Date, expiresAt: Date, documents: [EnvelopeDocumentsInner], recipients: [EnvelopeRecipientsInner], recipientId: String? = nil) {
        self.id = id
        self.title = title
        self.status = status
        self.sealFailure = sealFailure
        self.sealedCopy = sealedCopy
        self.routing = routing
        self.createdAt = createdAt
        self.expiresAt = expiresAt
        self.documents = documents
        self.recipients = recipients
        self.recipientId = recipientId
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case title
        case status
        case sealFailure = "seal_failure"
        case sealedCopy = "sealed_copy"
        case routing
        case createdAt = "created_at"
        case expiresAt = "expires_at"
        case documents
        case recipients
        case recipientId = "recipient_id"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(status, forKey: .status)
        try container.encode(sealFailure, forKey: .sealFailure)
        try container.encode(sealedCopy, forKey: .sealedCopy)
        try container.encode(routing, forKey: .routing)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(expiresAt, forKey: .expiresAt)
        try container.encode(documents, forKey: .documents)
        try container.encode(recipients, forKey: .recipients)
        try container.encodeIfPresent(recipientId, forKey: .recipientId)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension Envelope: Identifiable {}
