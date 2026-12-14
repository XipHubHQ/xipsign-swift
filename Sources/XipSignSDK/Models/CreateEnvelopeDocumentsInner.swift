import Foundation

public struct CreateEnvelopeDocumentsInner: Sendable, Codable, ParameterConvertible, Hashable {

    public enum ContentType: String, Sendable, Codable, CaseIterable {
        case applicationSlashPdf = "application/pdf"
    }
    public private(set) var name: String
    public private(set) var contentType: ContentType
    public private(set) var contentBase64: String

    public init(name: String, contentType: ContentType, contentBase64: String) {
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

