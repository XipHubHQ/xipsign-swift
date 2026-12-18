import Foundation

public struct EnvelopeRecipientsInner: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var order: Int64
    public private(set) var name: String
    public private(set) var email: String
    public private(set) var role: String
    public private(set) var status: String
    public private(set) var signedAt: Date?
    public private(set) var declinedAt: Date?
    public private(set) var declineReason: String?

    public init(id: String, order: Int64, name: String, email: String, role: String, status: String, signedAt: Date?, declinedAt: Date?, declineReason: String?) {
        self.id = id
        self.order = order
        self.name = name
        self.email = email
        self.role = role
        self.status = status
        self.signedAt = signedAt
        self.declinedAt = declinedAt
        self.declineReason = declineReason
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case order
        case name
        case email
        case role
        case status
        case signedAt = "signed_at"
        case declinedAt = "declined_at"
        case declineReason = "decline_reason"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(order, forKey: .order)
        try container.encode(name, forKey: .name)
        try container.encode(email, forKey: .email)
        try container.encode(role, forKey: .role)
        try container.encode(status, forKey: .status)
        try container.encode(signedAt, forKey: .signedAt)
        try container.encode(declinedAt, forKey: .declinedAt)
        try container.encode(declineReason, forKey: .declineReason)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension EnvelopeRecipientsInner: Identifiable {}
