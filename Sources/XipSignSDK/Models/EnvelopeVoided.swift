import Foundation

public struct EnvelopeVoided: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var status: String
    public private(set) var voidedAt: Date

    public init(id: String, status: String, voidedAt: Date) {
        self.id = id
        self.status = status
        self.voidedAt = voidedAt
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case status
        case voidedAt = "voided_at"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(status, forKey: .status)
        try container.encode(voidedAt, forKey: .voidedAt)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension EnvelopeVoided: Identifiable {}
