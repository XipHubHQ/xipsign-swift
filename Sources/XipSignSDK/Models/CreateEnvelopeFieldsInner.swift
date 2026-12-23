import Foundation

public struct CreateEnvelopeFieldsInner: Sendable, Codable, ParameterConvertible, Hashable {

    public enum Kind: String, Sendable, Codable, CaseIterable {
        case signature = "signature"
        case initials = "initials"
        case date = "date"
        case name = "name"
        case text = "text"
        case checkbox = "checkbox"
        case attachment = "attachment"
    }
    public private(set) var kind: Kind
    public private(set) var recipient: Int64
    public private(set) var document: Int64
    public private(set) var page: Int64
    public private(set) var x: Int64
    public private(set) var y: Int64
    public private(set) var width: Int64
    public private(set) var height: Int64
    public private(set) var shownWhen: CreateEnvelopeFieldsInnerShownWhen?
    public private(set) var value: JSONValue?
    public private(set) var label: String?

    public init(kind: Kind, recipient: Int64, document: Int64, page: Int64, x: Int64, y: Int64, width: Int64, height: Int64, shownWhen: CreateEnvelopeFieldsInnerShownWhen? = nil, value: JSONValue? = nil, label: String? = nil) {
        self.kind = kind
        self.recipient = recipient
        self.document = document
        self.page = page
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.shownWhen = shownWhen
        self.value = value
        self.label = label
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case kind
        case recipient
        case document
        case page
        case x
        case y
        case width
        case height
        case shownWhen = "shown_when"
        case value
        case label
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(kind, forKey: .kind)
        try container.encode(recipient, forKey: .recipient)
        try container.encode(document, forKey: .document)
        try container.encode(page, forKey: .page)
        try container.encode(x, forKey: .x)
        try container.encode(y, forKey: .y)
        try container.encode(width, forKey: .width)
        try container.encode(height, forKey: .height)
        try container.encodeIfPresent(shownWhen, forKey: .shownWhen)
        try container.encodeIfPresent(value, forKey: .value)
        try container.encodeIfPresent(label, forKey: .label)
    }
}

