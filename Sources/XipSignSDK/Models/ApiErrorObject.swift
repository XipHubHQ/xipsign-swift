import Foundation

public struct ApiErrorObject: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var code: String
    public private(set) var message: String
    public private(set) var details: JSONValue?
    public private(set) var requestId: String
    public private(set) var validVersions: [String]?

    public init(code: String, message: String, details: JSONValue? = nil, requestId: String, validVersions: [String]? = nil) {
        self.code = code
        self.message = message
        self.details = details
        self.requestId = requestId
        self.validVersions = validVersions
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case code
        case message
        case details
        case requestId = "request_id"
        case validVersions = "valid_versions"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(code, forKey: .code)
        try container.encode(message, forKey: .message)
        try container.encodeIfPresent(details, forKey: .details)
        try container.encode(requestId, forKey: .requestId)
        try container.encodeIfPresent(validVersions, forKey: .validVersions)
    }
}

