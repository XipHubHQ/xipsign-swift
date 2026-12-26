import Foundation

public struct SignSigningRequest: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var fields: [SignSigningRequestFieldsInner]?
    public private(set) var timeZone: String?
    public private(set) var instruction: String?
    public private(set) var reference: String?

    public init(fields: [SignSigningRequestFieldsInner]? = nil, timeZone: String? = nil, instruction: String? = nil, reference: String? = nil) {
        self.fields = fields
        self.timeZone = timeZone
        self.instruction = instruction
        self.reference = reference
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case fields
        case timeZone = "time_zone"
        case instruction
        case reference
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(fields, forKey: .fields)
        try container.encodeIfPresent(timeZone, forKey: .timeZone)
        try container.encodeIfPresent(instruction, forKey: .instruction)
        try container.encodeIfPresent(reference, forKey: .reference)
    }
}

