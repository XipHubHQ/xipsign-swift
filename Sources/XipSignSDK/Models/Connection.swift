import Foundation

public struct Connection: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var organization: ConnectionOrganization

    public init(organization: ConnectionOrganization) {
        self.organization = organization
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case organization
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(organization, forKey: .organization)
    }
}

