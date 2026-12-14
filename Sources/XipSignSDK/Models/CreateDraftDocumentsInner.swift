import Foundation

public struct CreateDraftDocumentsInner: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var name: String
    public private(set) var url: String
    public private(set) var sha256: String
    public private(set) var origin: String

    public init(name: String, url: String, sha256: String, origin: String) {
        self.name = name
        self.url = url
        self.sha256 = sha256
        self.origin = origin
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case name
        case url
        case sha256
        case origin
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(url, forKey: .url)
        try container.encode(sha256, forKey: .sha256)
        try container.encode(origin, forKey: .origin)
    }
}

