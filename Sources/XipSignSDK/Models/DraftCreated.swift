import Foundation

public struct DraftCreated: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var prepareUrl: String?
    public private(set) var expiresAt: Date

    public init(id: String, prepareUrl: String?, expiresAt: Date) {
        self.id = id
        self.prepareUrl = prepareUrl
        self.expiresAt = expiresAt
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case prepareUrl = "prepare_url"
        case expiresAt = "expires_at"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(prepareUrl, forKey: .prepareUrl)
        try container.encode(expiresAt, forKey: .expiresAt)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension DraftCreated: Identifiable {}
