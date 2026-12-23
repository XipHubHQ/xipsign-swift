import Foundation

public struct SigningRequestFieldsInner: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var kind: String
    public private(set) var documentId: String
    public private(set) var page: Int64
    public private(set) var x: Int64
    public private(set) var y: Int64
    public private(set) var width: Int64
    public private(set) var height: Int64
    public private(set) var text: String?
    public private(set) var checked: Bool?
    public private(set) var shownWhen: SigningRequestFieldsInnerShownWhen?
    public private(set) var label: String?
    public private(set) var attached: SigningRequestFieldsInnerAttached?
    public private(set) var maxBytes: Int64?

    public init(id: String, kind: String, documentId: String, page: Int64, x: Int64, y: Int64, width: Int64, height: Int64, text: String?, checked: Bool?, shownWhen: SigningRequestFieldsInnerShownWhen?, label: String?, attached: SigningRequestFieldsInnerAttached?, maxBytes: Int64?) {
        self.id = id
        self.kind = kind
        self.documentId = documentId
        self.page = page
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.text = text
        self.checked = checked
        self.shownWhen = shownWhen
        self.label = label
        self.attached = attached
        self.maxBytes = maxBytes
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case kind
        case documentId = "document_id"
        case page
        case x
        case y
        case width
        case height
        case text
        case checked
        case shownWhen = "shown_when"
        case label
        case attached
        case maxBytes = "max_bytes"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(kind, forKey: .kind)
        try container.encode(documentId, forKey: .documentId)
        try container.encode(page, forKey: .page)
        try container.encode(x, forKey: .x)
        try container.encode(y, forKey: .y)
        try container.encode(width, forKey: .width)
        try container.encode(height, forKey: .height)
        try container.encode(text, forKey: .text)
        try container.encode(checked, forKey: .checked)
        try container.encode(shownWhen, forKey: .shownWhen)
        try container.encode(label, forKey: .label)
        try container.encode(attached, forKey: .attached)
        try container.encode(maxBytes, forKey: .maxBytes)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension SigningRequestFieldsInner: Identifiable {}
