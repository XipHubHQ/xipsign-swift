// What a call reads. The API sends null for a member it has no value for yet, as an envelope not yet
// signed or sealed, a last page, or a session or a draft whose address was given once, and the SDK
// reads each as nil. A path parameter is one segment of the path. An id that names no envelope never
// reads another route's answer as a value. And a time is read only in the document's form.

import Foundation
import Testing

@testable import XipSignSDK

extension Specs {
    private static let envelope = #"""
        {"id":"01JF8Q4ZK3M7T2V9W5X1YH0RAB","title":"Closing agreement, 12 Alder Court","status":"sent",
         "seal_failure":null,"sealed_copy":null,"routing":"in_order","created_at":"2026-12-10T14:02:11.000Z",
         "expires_at":"2027-01-09T14:02:11.000Z",
         "documents":[{"id":"01JF8Q4ZK3M7T2V9W5X1YH0RAC","name":"Closing agreement.pdf","content_type":"application/pdf",
          "size_bytes":214310,"sha256":"b7da50ac77d2dabfbcb0375f0ac15aab948283537ee4b7860a0f4dc31c81382d"}],
         "recipients":[{"id":"01JF8Q4ZK3M7T2V9W5X1YH0RAD","order":1,"name":"Jordan Reyes","email":"jordan.reyes@example.com",
          "role":"signer","status":"sent","signed_at":null,"declined_at":null,"decline_reason":null}]}
        """#

    private static let page = #"""
        {"data":[{"id":"01JF8Q4ZK3M7T2V9W5X1YH0RAB","title":"Closing agreement, 12 Alder Court","status":"sent",
          "recipients":["Jordan Reyes"],"waiting_on":["Jordan Reyes"],"declined_by":null,
          "updated_at":"2026-12-10T14:02:11.000Z","state":"waiting"}],
         "has_more":false,"next_cursor":null,"previous_cursor":null}
        """#

    private static let session = #"""
        {"id":"s","envelope_id":"e","recipient_id":"r","origin":"https://app.example.com","embed_url":null,
         "expires_at":"2026-12-10T14:32:11.000Z"}
        """#

    private static let draft = #"""
        {"id":"d","prepare_url":null,"expires_at":"2026-12-10T14:58:40.000Z"}
        """#

    @Test func anEnvelopeNotYetSignedOrSealedIsRead() async throws {
        StandIn.begin(.json(200, Self.envelope))
        let envelope = try await Specs.client().getEnvelope(id: Answers.id)
        #expect(envelope.sealedCopy == nil)
        #expect(envelope.sealFailure == nil)
        let recipient = try #require(envelope.recipients.first)
        #expect(recipient.signedAt == nil)
        #expect(recipient.declinedAt == nil)
        #expect(recipient.declineReason == nil)
    }

    @Test func aLastPageIsRead() async throws {
        StandIn.begin(.json(200, Self.page))
        let page = try await Specs.client().listEnvelopes()
        #expect(page.nextCursor == nil)
        #expect(page.previousCursor == nil)
        #expect(page.data.first?.declinedBy == nil)
    }

    @Test func aSessionAndADraftAnsweredAgainAreRead() async throws {
        let client = try Specs.client()
        StandIn.begin(.json(201, Self.session))
        let session = try await client.createSigningSession(
            id: Answers.id,
            idempotencyKey: Answers.once,
            createSigningSession: CreateSigningSession(recipientId: "r", origin: "https://app.example.com")
        )
        #expect(session.embedUrl == nil)
        let example = try #require(Document.offered.first { $0.id == "createDraft" }).request
        let request = try CodableHelper().decode(CreateDraft.self, from: example).get()
        StandIn.begin(.json(201, Self.draft))
        let draft = try await client.createDraft(idempotencyKey: Answers.once, createDraft: request)
        #expect(draft.prepareUrl == nil)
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
