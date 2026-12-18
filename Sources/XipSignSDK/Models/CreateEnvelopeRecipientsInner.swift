import Foundation

public struct CreateEnvelopeRecipientsInner: Sendable, Codable, ParameterConvertible, Hashable {

    public enum Role: String, Sendable, Codable, CaseIterable {
        case signer = "signer"
        case copy = "copy"
    }
    public private(set) var name: String
    public private(set) var email: String
    public private(set) var role: Role? = .signer

    public init(name: String, email: String, role: Role? = .signer) {
        self.name = name
        self.email = email
        self.role = role
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case name
        case email
        case role
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(email, forKey: .email)
        try container.encodeIfPresent(role, forKey: .role)
    }
}

