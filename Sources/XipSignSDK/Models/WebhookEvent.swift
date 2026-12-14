import Foundation

public struct WebhookEvent: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var type: String
    public private(set) var apiVersion: String
    public private(set) var createdAt: Date
    public private(set) var data: Envelope

    public init(id: String, type: String, apiVersion: String, createdAt: Date, data: Envelope) {
        self.id = id
        self.type = type
        self.apiVersion = apiVersion
        self.createdAt = createdAt
        self.data = data
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case type
        case apiVersion = "api_version"
        case createdAt = "created_at"
        case data
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(type, forKey: .type)
        try container.encode(apiVersion, forKey: .apiVersion)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(data, forKey: .data)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension WebhookEvent: Identifiable {}
