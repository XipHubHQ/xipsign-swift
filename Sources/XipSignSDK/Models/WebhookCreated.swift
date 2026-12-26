import Foundation

public struct WebhookCreated: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var url: String
    public private(set) var events: [String]
    public private(set) var createdAt: Date
    public private(set) var secret: String?

    public init(id: String, url: String, events: [String], createdAt: Date, secret: String?) {
        self.id = id
        self.url = url
        self.events = events
        self.createdAt = createdAt
        self.secret = secret
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case url
        case events
        case createdAt = "created_at"
        case secret
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(url, forKey: .url)
        try container.encode(events, forKey: .events)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(secret, forKey: .secret)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension WebhookCreated: Identifiable {}
