import Foundation

public struct CreateSigningSession: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var recipientId: String
    public private(set) var origin: String

    public init(recipientId: String, origin: String) {
        self.recipientId = recipientId
        self.origin = origin
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case recipientId = "recipient_id"
        case origin
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(recipientId, forKey: .recipientId)
        try container.encode(origin, forKey: .origin)
    }
}

