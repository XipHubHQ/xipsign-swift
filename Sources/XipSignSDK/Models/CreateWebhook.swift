import Foundation

public struct CreateWebhook: Sendable, Codable, ParameterConvertible, Hashable {

    public enum Events: String, Sendable, Codable, CaseIterable {
        case envelopePeriodCompleted = "envelope.completed"
        case envelopePeriodDeclined = "envelope.declined"
        case envelopePeriodExpired = "envelope.expired"
        case envelopePeriodVoided = "envelope.voided"
        case recipientPeriodSigned = "recipient.signed"
        case recipientPeriodApproved = "recipient.approved"
        case recipientPeriodHandedOff = "recipient.handed_off"
    }
    /** A webhook takes an https address on port 443 whose host resolves only to public addresses. */
    public private(set) var url: String
    public private(set) var events: [Events]

    public init(url: String, events: [Events]) {
        self.url = url
        self.events = events
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case url
        case events
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(url, forKey: .url)
        try container.encode(events, forKey: .events)
    }
}

