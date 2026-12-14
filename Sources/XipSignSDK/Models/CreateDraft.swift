import Foundation

public struct CreateDraft: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var senderEmail: String
    public private(set) var documents: [CreateDraftDocumentsInner]

    public init(senderEmail: String, documents: [CreateDraftDocumentsInner]) {
        self.senderEmail = senderEmail
        self.documents = documents
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case senderEmail = "sender_email"
        case documents
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(senderEmail, forKey: .senderEmail)
        try container.encode(documents, forKey: .documents)
    }
}

