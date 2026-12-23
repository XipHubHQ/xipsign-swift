import Foundation

public struct SigningRequest: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var envelope: SigningRequestEnvelope
    public private(set) var sender: SigningRequestSender
    public private(set) var recipient: SigningRequestRecipient
    public private(set) var fields: [SigningRequestFieldsInner]
    public private(set) var documents: [SigningRequestDocumentsInner]
    public private(set) var filled: [SigningRequestFilledInner]

    public init(envelope: SigningRequestEnvelope, sender: SigningRequestSender, recipient: SigningRequestRecipient, fields: [SigningRequestFieldsInner], documents: [SigningRequestDocumentsInner], filled: [SigningRequestFilledInner]) {
        self.envelope = envelope
        self.sender = sender
        self.recipient = recipient
        self.fields = fields
        self.documents = documents
        self.filled = filled
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case envelope
        case sender
        case recipient
        case fields
        case documents
        case filled
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(envelope, forKey: .envelope)
        try container.encode(sender, forKey: .sender)
        try container.encode(recipient, forKey: .recipient)
        try container.encode(fields, forKey: .fields)
        try container.encode(documents, forKey: .documents)
        try container.encode(filled, forKey: .filled)
    }
}

