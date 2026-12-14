import Foundation

public struct ConvertDocument: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var name: String
    public private(set) var contentBase64: String

    public init(name: String, contentBase64: String) {
        self.name = name
        self.contentBase64 = contentBase64
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case name
        case contentBase64 = "content_base64"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(contentBase64, forKey: .contentBase64)
    }
}

