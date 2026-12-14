import Foundation

public struct ConvertedDocument: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var name: String
    public private(set) var contentType: String
    public private(set) var contentBase64: String

    public init(name: String, contentType: String, contentBase64: String) {
        self.name = name
        self.contentType = contentType
        self.contentBase64 = contentBase64
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case name
        case contentType = "content_type"
        case contentBase64 = "content_base64"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(contentType, forKey: .contentType)
        try container.encode(contentBase64, forKey: .contentBase64)
    }
}

