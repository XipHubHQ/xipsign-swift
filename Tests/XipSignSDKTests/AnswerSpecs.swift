// What a call reads. A member an answer must hold that may be null, as an envelope's sealed copy before
// it is sealed or a page's next cursor on the last page, is read as nil where the answer holds null,
// and an answer that leaves it out can't be read. A path parameter is one segment of the path. An id
// that names no envelope never reads another route's answer as a value. And a time is read only in
// the document's form.

import Foundation
import Testing

@testable import XipSignSDK

/// A member an answer must hold that may be null, as the document has it, and the call whose example
/// answer holds it.
struct MayBeNull: Sendable, CustomTestStringConvertible {
    let operation: OfferedOperation
    /// Where the member is in the answer: each name, "[]" standing for each item of a list.
    let path: [String]

    var testDescription: String { operation.id + " " + path.joined(separator: ".") }

    /// Each one the document gives, in the answer of each call the SDK offers.
    static let all: [MayBeNull] = Document.offered.flatMap { operation in
        operation.mayBeNull.map { MayBeNull(operation: operation, path: $0) }
    }
}

extension Specs {
    // The document's answers and its webhooks' event hold such members, so that the specs that read
    // them have cases.
    @Test func theDocumentsAnswersAndEventHoldMembersThatMayBeNull() {
        #expect(!MayBeNull.all.isEmpty)
        #expect(!Document.mayBeNull(inSchema: "WebhookEvent").isEmpty)
    }

    @Test(
        "A member an answer must hold that may be null is read as nil, and an answer that leaves it out can't be read",
        arguments: MayBeNull.all
    )
    func aMemberThatMayBeNullIsReadAsNilAndCantBeLeftOut(_ given: MayBeNull) async throws {
        let operation = given.operation
        let example = try JSONSerialization.jsonObject(with: operation.answer)
        try #require(!Document.values(at: given.path, in: example).isEmpty, "The example doesn't hold it.")
        let client = try Specs.client()

        let withNull = Document.changing(given.path, in: example, toNull: true)
        StandIn.begin(.of(operation.status, try JSONSerialization.data(withJSONObject: withNull), operation.headers))
        let read = try await Specs.call(operation.id, client, operation.request)
        let model = try #require(read)
        let written = try JSONSerialization.jsonObject(with: try CodableHelper().encode(model).get())
        let values = Document.values(at: given.path, in: written)
        let readAsNil = !values.isEmpty && values.allSatisfy { $0 is NSNull }
        #expect(readAsNil, "Read as a value where the answer holds null.")

        let without = Document.changing(given.path, in: example, toNull: false)
        StandIn.begin(.of(operation.status, try JSONSerialization.data(withJSONObject: without), operation.headers))
        let failure = await Specs.failure { try await Specs.call(operation.id, client, operation.request) }
        guard case let .error(status, data, response, cause)? = failure else {
            Issue.record("Read where the answer leaves it out.")
            return
        }
        #expect(status == operation.status && data == nil && response == nil)
        #expect(cause as? XipSignError == .unreadableAnswer)
    }

    @Test(
        "A path parameter is one segment of the path, a slash in it sent as %2F",
        arguments: ["a/b", "x/../y"]
    )
    func aPathParameterIsOneSegment(id: String) async throws {
        let segment = id.replacingOccurrences(of: "/", with: "%2F")
        for operation in Document.offered where operation.path.contains("{id}") {
            StandIn.begin(.of(operation.status, operation.answer, operation.headers))
            _ = try await Specs.call(operation.id, try Specs.client(), operation.request, id: id)
            let sent = try #require(StandIn.seen.first, "\(operation.id)")
            let path = URLComponents(url: sent.url, resolvingAgainstBaseURL: false)?.percentEncodedPath
            #expect(path == operation.path.replacingOccurrences(of: "{id}", with: segment), "\(operation.id)")
        }
    }

    // Whichever route such a request reaches, the list's answer is the one a value could be read from:
    // each call's model refuses it, and removing a webhook takes a 204 alone.
    @Test(
        "An id that names nothing never reads the list's answer as a value",
        arguments: ["", ".", ".."]
    )
    func anIdThatNamesNothingReadsNoValue(id: String) async throws {
        let list = try #require(Document.offered.first { $0.id == "listEnvelopes" })
        for operation in Document.offered where operation.path.contains("{id}") {
            StandIn.begin(.of(list.status, list.answer, list.headers))
            let client = try Specs.client()
            let failure = await Specs.failure { try await Specs.call(operation.id, client, operation.request, id: id) }
            guard case let .error(_, _, _, cause)? = failure else {
                Issue.record("\(operation.id) read the list as a value for \(id.debugDescription).")
                continue
            }
            #expect(cause as? XipSignError == .unreadableAnswer, "\(operation.id)")
        }
    }

    @Test(
        "A time in any form but the document's is read as none",
        arguments: [
            "2026-12-14", "2026-12-14T10:00:00", "2026-12-14T10:00Z", "2026-12-14 10:00:00Z",
            "2026-12-14t10:00:00z", "2026-12-14T10:00:00+0100", "2026-12-14T10:00:00+01",
            "2026-02-30T10:00:00Z", "2027-02-29T10:00:00Z", "2026-12-14T24:00:00Z", "2026-12-14T23:59:60Z",
            "2026-12-14T10:00:00.Z", " 2026-12-14T10:00:00Z", "2026-12-14T10:00:00Z ", "2026-12-14T10:00:00Z\n",
            "\u{FF12}\u{FF10}\u{FF12}\u{FF16}-12-14T10:00:00Z", "\u{0662}\u{0660}\u{0662}\u{0666}-12-14T10:00:00Z",
            "2026-1-14T10:00:00Z", "",
        ]
    )
    func aTimeInAnotherFormIsReadAsNone(time: String) {
        #expect(Self.failedAt(time) == nil)
    }

    @Test(
        "A time of the document's form is read as the instant it names",
        arguments: [
            ("2026-12-14T10:00:00Z", 1_797_242_400),
            ("2026-12-14T10:00:00.5Z", 1_797_242_400.5),
            ("2026-12-14T10:00:00.250000Z", 1_797_242_400.25),
            ("2026-12-14T10:00:00+01:00", 1_797_238_800),
            ("2026-12-14T10:00:00-05:30", 1_797_262_200),
            ("2028-02-29T00:00:00Z", 1_835_395_200),
            ("2000-02-29T23:59:59Z", 951_868_799),
        ] as [(String, TimeInterval)]
    )
    func aTimeOfTheDocumentsFormIsRead(time: String, seconds: TimeInterval) {
        #expect(Self.failedAt(time)?.timeIntervalSince1970 == seconds)
    }

    private static let approver = #"""
        {"id":"a","order":1,"name":"Ada","email":"ada@example.com","role":"approver","host_email":null,"status":"approved",
         "signed_at":null,"approved_at":"2026-12-10T21:12:04.000Z","declined_at":null,"decline_reason":null,
         "handed_off_at":null,"handed_off_to":null}
        """#

    private static let handedOff = #"""
        {"id":"b","order":2,"name":"Bo","email":"bo@example.com","role":"signer","host_email":"host@example.com",
         "status":"handed_off","signed_at":null,"approved_at":null,"declined_at":null,"decline_reason":null,
         "handed_off_at":"2026-12-10T21:12:04.000Z","handed_off_to":"Cy"}
        """#

    private static func envelope(status: String, recipients: [String], more: String = "") -> String {
        #"""
        {"id":"e","title":"t","status":"\#(status)","seal_failure":null,"sealed_copy":null,"routing":"in_order",
         "created_at":"2026-12-10T14:02:11.000Z","expires_at":"2027-01-09T14:02:11.000Z","documents":[],
         "recipients":[\#(recipients.joined(separator: ","))]\#(more)}
        """#
    }

    /// A signing request with one attachment field, and a filled field for each value given.
    private static func signingRequest(filled values: [String]) -> String {
        let filled = values.map {
            #"{"id":"p","kind":"text","document_id":"d","page":1,"x":72,"y":560,"width":180,"height":20,"value":\#($0)}"#
        }
        return #"""
            {"envelope":{"id":"e","title":"t","status":"sent","expires_at":"2027-01-09T14:02:11.000Z"},
             "sender":{"name":"Larkmoor Title"},
             "recipient":{"id":"r","order":1,"name":"Jordan Reyes","email":"jordan.reyes@example.com",
                          "role":"signer","status":"pending"},
             "documents":[],
             "fields":[{"id":"f","kind":"attachment","document_id":"d","page":1,"x":72,"y":640,"width":180,"height":48,
                        "text":null,"checked":null,"shown_when":{"field_id":"c","checked":true},"label":"Your photo ID",
                        "attached":{"sha256":"\#(String(repeating: "a", count: 64))","name":"id.pdf","pages":2},
                        "max_bytes":1048576}],
             "filled":[\#(filled.joined(separator: ","))]}
            """#
    }

    @Test func anApproverAHandOffAndAHostAreRead() async throws {
        StandIn.begin(.json(200, Self.envelope(status: "sent", recipients: [Self.approver, Self.handedOff])))
        let envelope = try await Specs.client().getEnvelope(id: Answers.id)
        let instant = Date(timeIntervalSince1970: 1_796_937_124)
        #expect(envelope.recipients.map(\.role) == ["approver", "signer"])
        #expect(envelope.recipients.map(\.status) == ["approved", "handed_off"])
        #expect(envelope.recipients.map(\.approvedAt) == [instant, nil])
        #expect(envelope.recipients.map(\.handedOffAt) == [nil, instant])
        #expect(envelope.recipients.map(\.handedOffTo) == [nil, "Cy"])
        #expect(envelope.recipients.map(\.hostEmail) == [nil, "host@example.com"])
        #expect(envelope.recipientId == nil)
    }

    @Test func aFieldsConditionAndItsAttachmentAreRead() async throws {
        StandIn.begin(.json(200, Self.signingRequest(filled: [])))
        let request = try await Specs.client(key: Answers.token).getSigningRequest(id: Answers.id)
        let field = try #require(request.fields.first)
        #expect(field.kind == "attachment")
        #expect(field.shownWhen?.fieldId == "c")
        #expect(field.shownWhen?.checked == true)
        #expect(field.label == "Your photo ID")
        #expect(field.attached?.name == "id.pdf")
        #expect(field.attached?.pages == 2)
        #expect(field.maxBytes == 1_048_576)
    }

    // A role, a status, a field's kind or a member added to the API after this SDK was made doesn't keep
    // an answer from being read: each is read as the words sent.
    @Test func whatIsAddedLaterIsReadInAnAnswer() async throws {
        let recipient = Self.approver
            .replacingOccurrences(of: #""role":"approver""#, with: #""role":"witness","seat":{"row":2}"#)
            .replacingOccurrences(of: #""status":"approved""#, with: #""status":"watching""#)
        StandIn.begin(.json(200, Self.envelope(status: "archived", recipients: [recipient], more: #","starred":true"#)))
        let envelope = try await Specs.client().getEnvelope(id: Answers.id)
        #expect(envelope.status == "archived")
        #expect(envelope.recipients.map(\.role) == ["witness"])
        #expect(envelope.recipients.map(\.status) == ["watching"])

        let request = Self.signingRequest(filled: [])
            .replacingOccurrences(of: #""kind":"attachment""#, with: #""kind":"stamp","seat":2"#)
        StandIn.begin(.json(200, request))
        let read = try await Specs.client(key: Answers.token).getSigningRequest(id: Answers.id)
        #expect(read.fields.map(\.kind) == ["stamp"])
    }

    @Test func eachKindOfFilledValueIsRead() async throws {
        let values = [
            #"{"kind":"text","text":"$250,000"}"#,
            #"{"kind":"day","day":"2026-12-10"}"#,
            #"{"kind":"checkbox","checked":false}"#,
            #"{"kind":"file","name":"id.pdf"}"#,
            #"{"kind":"mark","mark_sha256":"abc","signer":{"name":"Jordan Reyes"}}"#,
        ]
        StandIn.begin(.json(200, Self.signingRequest(filled: values)))
        let request = try await Specs.client(key: Answers.token).getSigningRequest(id: Answers.id)
        let read = request.filled.map(\.value)
        let expected: [SigningRequestFilledInnerValue] = [
            .text("$250,000"),
            .day("2026-12-10"),
            .checkbox(checked: false),
            .file(name: "id.pdf"),
            .mark(sha256: "abc", signer: SigningRequestFilledInnerValueSigner(name: "Jordan Reyes")),
        ]
        #expect(read == expected)
        #expect(read.map(\.kind) == ["text", "day", "checkbox", "file", "mark"])
        let written = try CodableHelper().encode(read).get()
        #expect(Document.canonical(written) == Document.canonical(Data("[\(values.joined(separator: ","))]".utf8)))
    }

    // A value of a kind added later is handed on as it came, though its members be those of a kind this
    // SDK knows, while a value of a known kind is held to that kind's own members.
    @Test func aFilledValueOfAKindAddedLaterIsHandedOnAsItCame() async throws {
        let stamp = #"{"kind":"stamp","text":"Received","count":2,"seal":{"name":"Larkmoor","shown":true},"none":null}"#
        let note = #"{"kind":"note","text":"Received"}"#
        StandIn.begin(.json(200, Self.signingRequest(filled: [stamp, note])))
        let client = try Specs.client(key: Answers.token)
        let request = try await client.getSigningRequest(id: Answers.id)
        let read = request.filled.map(\.value)
        let stamped: [String: JSONValue] = [
            "text": .string("Received"),
            "count": .int(2),
            "seal": .dictionary(["name": .string("Larkmoor"), "shown": .bool(true)]),
            "none": JSONValue.null,
        ]
        let expected: [SigningRequestFilledInnerValue] = [
            .other(kind: "stamp", members: stamped),
            .other(kind: "note", members: ["text": .string("Received")]),
        ]
        #expect(read == expected)
        #expect(read.map(\.kind) == ["stamp", "note"])
        let written = try CodableHelper().encode(read).get()
        #expect(Document.canonical(written) == Document.canonical(Data("[\(stamp),\(note)]".utf8)))

        StandIn.begin(.json(200, Self.signingRequest(filled: [#"{"kind":"text","day":"2026-12-10"}"#])))
        let failure = await Specs.failure { try await client.getSigningRequest(id: Answers.id) }
        guard case let .error(_, _, _, cause)? = failure else {
            Issue.record("A text with no text was read.")
            return
        }
        #expect(cause as? XipSignError == .unreadableAnswer)
    }

    @Test(
        "A refusal's code is read as the API sends it, one added after this SDK was made too",
        arguments: [
            (403, "signing_limit_required"),
            (409, "already_approved"),
            (409, "already_handed_off"),
            (409, "hand_over_required"),
            (400, "a_code_added_later"),
        ] as [(Int, String)]
    )
    func aRefusalsCodeIsRead(status: Int, code: String) async throws {
        StandIn.begin(.json(status, Answers.refusal(code)))
        let client = try Specs.client(key: Answers.token)
        let failure = await Specs.failure { try await client.getSigningRequest(id: Answers.id) }
        #expect(failure?.refusal?.code == code)
    }

    // Removing a webhook is answered 204 with no body. Any other success isn't the API's answer.
    @Test func aWebhookIsRemovedByA204AndByNoOtherSuccess() async throws {
        let client = try Specs.client(key: Answers.token)
        StandIn.begin(.of(204, Data()))
        try await client.deleteWebhook(id: Answers.id)
        #expect(StandIn.seen.map(\.method) == ["DELETE"])

        for (status, body) in [(200, ""), (202, "{}"), (200, "<p>Signed out</p>")] {
            StandIn.begin(.json(status, body))
            let failure = await Specs.failure { try await client.deleteWebhook(id: Answers.id) }
            guard case let .error(seen, data, response, cause)? = failure else {
                Issue.record("A \(status) removed the webhook.")
                continue
            }
            #expect(seen == status && data == nil && response == nil)
            #expect(cause as? XipSignError == .unreadableAnswer)
        }

        StandIn.begin(.json(404, Answers.refusal("not_found")))
        let refused = await Specs.failure { try await client.deleteWebhook(id: Answers.id) }
        #expect(refused?.refusal?.code == "not_found")
    }

    /// The time a seal's failure is read at, by the coder every call reads its answer with, or nil
    /// where its text is read as no time.
    private static func failedAt(_ time: String) -> Date? {
        guard let body = try? JSONSerialization.data(withJSONObject: ["code": "x", "failed_at": time]),
              case let .success(failure) = CodableHelper().decode(EnvelopeSealFailure.self, from: body)
        else {
            return nil
        }
        return failure.failedAt
    }
}
