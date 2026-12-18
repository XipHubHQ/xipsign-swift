import Foundation

public struct EnvelopePageDataInner: Sendable, Codable, ParameterConvertible, Hashable {

    public private(set) var id: String
    public private(set) var title: String
    public private(set) var status: String
    public private(set) var recipients: [String]
    public private(set) var waitingOn: [String]
    public private(set) var declinedBy: String?
    public private(set) var updatedAt: Date
    public private(set) var state: String

    public init(id: String, title: String, status: String, recipients: [String], waitingOn: [String], declinedBy: String?, updatedAt: Date, state: String) {
        self.id = id
        self.title = title
        self.status = status
        self.recipients = recipients
        self.waitingOn = waitingOn
        self.declinedBy = declinedBy
        self.updatedAt = updatedAt
        self.state = state
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case id
        case title
        case status
        case recipients
        case waitingOn = "waiting_on"
        case declinedBy = "declined_by"
        case updatedAt = "updated_at"
        case state
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(status, forKey: .status)
        try container.encode(recipients, forKey: .recipients)
        try container.encode(waitingOn, forKey: .waitingOn)
        try container.encode(declinedBy, forKey: .declinedBy)
        try container.encode(updatedAt, forKey: .updatedAt)
        try container.encode(state, forKey: .state)
    }
}


@available(iOS 13, tvOS 13, watchOS 6, macOS 10.15, *)
extension EnvelopePageDataInner: Identifiable {}
