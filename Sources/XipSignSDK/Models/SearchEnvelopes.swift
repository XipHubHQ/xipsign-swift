import Foundation

public struct SearchEnvelopes: Sendable, Codable, ParameterConvertible, Hashable {

    public enum State: String, Sendable, Codable, CaseIterable {
        case waiting = "waiting"
        case completed = "completed"
        case declined = "declined"
        case expired = "expired"
        case canceled = "canceled"
    }
    public private(set) var q: String
    public private(set) var state: State?
    public private(set) var startingAfter: String?
    public private(set) var endingBefore: String?
    public private(set) var limit: Int? = 20

    public init(q: String, state: State? = nil, startingAfter: String? = nil, endingBefore: String? = nil, limit: Int? = 20) {
        self.q = q
        self.state = state
        self.startingAfter = startingAfter
        self.endingBefore = endingBefore
        self.limit = limit
    }

    public enum CodingKeys: String, CodingKey, CaseIterable {
        case q
        case state
        case startingAfter = "starting_after"
        case endingBefore = "ending_before"
        case limit
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(q, forKey: .q)
        try container.encodeIfPresent(state, forKey: .state)
        try container.encodeIfPresent(startingAfter, forKey: .startingAfter)
        try container.encodeIfPresent(endingBefore, forKey: .endingBefore)
        try container.encodeIfPresent(limit, forKey: .limit)
    }
}

