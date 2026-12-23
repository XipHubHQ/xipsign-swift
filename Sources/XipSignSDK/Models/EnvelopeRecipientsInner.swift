import Foundation

public struct EnvelopeRecipientsInner: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var order: Int64
    public private(set) var name: String
    public private(set) var email: String
    public private(set) var role: String
    public private(set) var hostEmail: String?
    public private(set) var status: String
    public private(set) var signedAt: Date?
    public private(set) var approvedAt: Date?
    public private(set) var declinedAt: Date?
    public private(set) var declineReason: String?
    public private(set) var handedOffAt: Date?
    public private(set) var handedOffTo: String?

    public init(id: String, order: Int64, name: String, email: String, role: String, hostEmail: String?, status: String, signedAt: Date?, approvedAt: Date?, declinedAt: Date?, declineReason: String?, handedOffAt: Date?, handedOffTo: String?) {
        self.id = id
        self.order = order
        self.name = name
        self.email = email
        self.role = role
        self.hostEmail = hostEmail
        self.status = status
        self.signedAt = signedAt
        self.approvedAt = approvedAt
        self.declinedAt = declinedAt
        self.declineReason = declineReason
        self.handedOffAt = handedOffAt
        self.handedOffTo = handedOffTo
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case order
        case name
        case email
        case role
        case hostEmail = "host_email"
        case status
        case signedAt = "signed_at"
        case approvedAt = "approved_at"
        case declinedAt = "declined_at"
        case declineReason = "decline_reason"
        case handedOffAt = "handed_off_at"
        case handedOffTo = "handed_off_to"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(order, forKey: .order)
        try container.encode(name, forKey: .name)
        try container.encode(email, forKey: .email)
        try container.encode(role, forKey: .role)
        try container.encode(hostEmail, forKey: .hostEmail)
        try container.encode(status, forKey: .status)
        try container.encode(signedAt, forKey: .signedAt)
        try container.encode(approvedAt, forKey: .approvedAt)
        try container.encode(declinedAt, forKey: .declinedAt)
        try container.encode(declineReason, forKey: .declineReason)
        try container.encode(handedOffAt, forKey: .handedOffAt)
        try container.encode(handedOffTo, forKey: .handedOffTo)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension EnvelopeRecipientsInner: Identifiable {}
