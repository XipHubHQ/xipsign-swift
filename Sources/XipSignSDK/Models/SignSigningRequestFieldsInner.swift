import Foundation

public struct SignSigningRequestFieldsInner: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var field: String
    public private(set) var text: String?
    public private(set) var checked: Bool?

    public init(field: String, text: String? = nil, checked: Bool? = nil) {
        self.field = field
        self.text = text
        self.checked = checked
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case field
        case text
        case checked
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(field, forKey: .field)
        try container.encodeIfPresent(text, forKey: .text)
        try container.encodeIfPresent(checked, forKey: .checked)
    }
}

