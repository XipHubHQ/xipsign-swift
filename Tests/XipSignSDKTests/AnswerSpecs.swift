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
    // each call's model refuses it.
    @Test(
        "An id that names no envelope never reads the list's answer as a value",
        arguments: ["", ".", ".."]
    )
    func anIdThatNamesNoEnvelopeReadsNoValue(id: String) async throws {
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
