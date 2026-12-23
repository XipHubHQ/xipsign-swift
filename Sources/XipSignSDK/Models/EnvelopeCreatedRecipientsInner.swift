import Foundation

public struct EnvelopeCreatedRecipientsInner: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var order: Int64
    public private(set) var name: String
    public private(set) var email: String
    public private(set) var role: String
    public private(set) var hostEmail: String?

    public init(id: String, order: Int64, name: String, email: String, role: String, hostEmail: String?) {
        self.id = id
        self.order = order
        self.name = name
        self.email = email
        self.role = role
        self.hostEmail = hostEmail
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case order
        case name
        case email
        case role
        case hostEmail = "host_email"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(order, forKey: .order)
        try container.encode(name, forKey: .name)
        try container.encode(email, forKey: .email)
        try container.encode(role, forKey: .role)
        try container.encode(hostEmail, forKey: .hostEmail)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension EnvelopeCreatedRecipientsInner: Identifiable {}
