import Foundation

public struct SigningRequestFieldsInnerAttached: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var sha256: String
    public private(set) var name: String
    public private(set) var pages: Int64

    public init(sha256: String, name: String, pages: Int64) {
        self.sha256 = sha256
        self.name = name
        self.pages = pages
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case sha256
        case name
        case pages
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(sha256, forKey: .sha256)
        try container.encode(name, forKey: .name)
        try container.encode(pages, forKey: .pages)
    }
}

