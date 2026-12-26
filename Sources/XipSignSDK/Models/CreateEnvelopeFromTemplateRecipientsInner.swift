import Foundation

public struct CreateEnvelopeFromTemplateRecipientsInner: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var name: String
    public private(set) var email: String
    public private(set) var hostEmail: String?

    public init(name: String, email: String, hostEmail: String? = nil) {
        self.name = name
        self.email = email
        self.hostEmail = hostEmail
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case name
        case email
        case hostEmail = "host_email"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(email, forKey: .email)
        try container.encodeIfPresent(hostEmail, forKey: .hostEmail)
    }
}

