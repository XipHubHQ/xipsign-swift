import Foundation

/// What a field a signing request's `filled` holds was filled with, told apart by its kind. A value of
/// each kind the API's document names holds that kind's own members, and an answer whose value lacks
/// one of them can't be read. A kind added to the API after this SDK was made is `other`, with the
/// members it came with.
public enum SigningRequestFilledInnerValue: Sendable, Codable, Hashable {
    /// The text of a text field.
    case text(String)
    /// The day of a date field, as the API writes it: 2026-12-10.
    case day(String)
    /// Whether a checkbox was checked.
    case checkbox(checked: Bool)
    /// The name of an attached file.
    case file(name: String)
    /// A signature or initials: the mark's SHA-256, and who signed.
    case mark(sha256: String, signer: SigningRequestFilledInnerValueSigner)
    /// A value of any other kind, with each member it came with but its kind.
    case other(kind: String, members: [String: JSONValue])

    /// The kind, as the API names it.
    public var kind: String {
        switch self {
        case .text: return "text"
        case .day: return "day"
        case .checkbox: return "checkbox"
        case .file: return "file"
        case .mark: return "mark"
        case let .other(kind, _): return kind
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decode(String.self, forKey: .kind)
        switch kind {
        case "text":
            let text = try container.decode(String.self, forKey: .text)
            self = .text(text)
        case "day":
            let day = try container.decode(String.self, forKey: .day)
            self = .day(day)
        case "checkbox":
            let checked = try container.decode(Bool.self, forKey: .checked)
            self = .checkbox(checked: checked)
        case "file":
            let name = try container.decode(String.self, forKey: .name)
            self = .file(name: name)
        case "mark":
            let sha256 = try container.decode(String.self, forKey: .markSha256)
            let signer = try container.decode(SigningRequestFilledInnerValueSigner.self, forKey: .signer)
            self = .mark(sha256: sha256, signer: signer)
        default:
            var members = try decoder.singleValueContainer().decode([String: JSONValue].self)
            members.removeValue(forKey: "kind")
            self = .other(kind: kind, members: members)
        }
    }

    public func encode(to encoder: Encoder) throws {
        var members: [String: JSONValue]
        switch self {
        case let .text(text):
            members = ["text": .string(text)]
        case let .day(day):
            members = ["day": .string(day)]
        case let .checkbox(checked):
            members = ["checked": .bool(checked)]
        case let .file(name):
            members = ["name": .string(name)]
        case let .mark(sha256, signer):
            members = ["mark_sha256": .string(sha256), "signer": .dictionary(["name": .string(signer.name)])]
        case let .other(_, others):
            members = others
        }
        members["kind"] = .string(kind)
        var container = encoder.singleValueContainer()
        try container.encode(members)
    }

    private enum CodingKeys: String, CodingKey {
        case kind, text, day, checked, name, signer
        case markSha256 = "mark_sha256"
    }
}
