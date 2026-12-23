import Foundation

public struct CreateEnvelopeFieldsInnerShownWhen: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var field: Int64
    public private(set) var checked: Bool

    public init(field: Int64, checked: Bool) {
        self.field = field
        self.checked = checked
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case field
        case checked
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(field, forKey: .field)
        try container.encode(checked, forKey: .checked)
    }
}

