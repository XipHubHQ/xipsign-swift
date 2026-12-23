import Foundation

public struct SigningRequestEnvelope: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var title: String
    public private(set) var status: String
    public private(set) var expiresAt: Date

    public init(id: String, title: String, status: String, expiresAt: Date) {
        self.id = id
        self.title = title
        self.status = status
        self.expiresAt = expiresAt
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case title
        case status
        case expiresAt = "expires_at"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(status, forKey: .status)
        try container.encode(expiresAt, forKey: .expiresAt)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension SigningRequestEnvelope: Identifiable {}
