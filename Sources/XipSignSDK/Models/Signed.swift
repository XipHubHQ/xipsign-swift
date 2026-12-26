import Foundation

public struct Signed: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var recipientStatus: String
    public private(set) var envelopeStatus: String
    public private(set) var signedAt: Date

    public init(recipientStatus: String, envelopeStatus: String, signedAt: Date) {
        self.recipientStatus = recipientStatus
        self.envelopeStatus = envelopeStatus
        self.signedAt = signedAt
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case recipientStatus = "recipient_status"
        case envelopeStatus = "envelope_status"
        case signedAt = "signed_at"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(recipientStatus, forKey: .recipientStatus)
        try container.encode(envelopeStatus, forKey: .envelopeStatus)
        try container.encode(signedAt, forKey: .signedAt)
    }
}

