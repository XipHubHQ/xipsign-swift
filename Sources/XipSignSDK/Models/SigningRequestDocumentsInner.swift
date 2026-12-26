import Foundation

public struct SigningRequestDocumentsInner: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var name: String
    public private(set) var contentType: String
    public private(set) var sizeBytes: Int64
    public private(set) var sha256: String
    public private(set) var link: SigningRequestDocumentsInnerLink

    public init(id: String, name: String, contentType: String, sizeBytes: Int64, sha256: String, link: SigningRequestDocumentsInnerLink) {
        self.id = id
        self.name = name
        self.contentType = contentType
        self.sizeBytes = sizeBytes
        self.sha256 = sha256
        self.link = link
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case name
        case contentType = "content_type"
        case sizeBytes = "size_bytes"
        case sha256
        case link
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(contentType, forKey: .contentType)
        try container.encode(sizeBytes, forKey: .sizeBytes)
        try container.encode(sha256, forKey: .sha256)
        try container.encode(link, forKey: .link)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension SigningRequestDocumentsInner: Identifiable {}
