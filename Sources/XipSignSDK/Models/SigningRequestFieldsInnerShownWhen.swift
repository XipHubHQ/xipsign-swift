import Foundation

public struct SigningRequestFieldsInnerShownWhen: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var fieldId: String
    public private(set) var checked: Bool

    public init(fieldId: String, checked: Bool) {
        self.fieldId = fieldId
        self.checked = checked
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case fieldId = "field_id"
        case checked
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(fieldId, forKey: .fieldId)
        try container.encode(checked, forKey: .checked)
    }
}

