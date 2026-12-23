// Each of the SDK's calls sends the request the API's document asks for: its method and path on the
// document's server, the key or a connected app's token, the version, every query parameter by the
// document's names, and every body as the document's example of it. The stand-in answers each with the
// document's own example, which the SDK reads, keeping every member. And each value the API takes in a
// request is sent by the document's names.

import Foundation
import Testing

@testable import XipSignSDK

extension Specs {
    @Test func theSDKHasACallForEveryOperationItOffersAndNoOther() throws {
        let calls = try [
            "Sources/XipSignSDK/APIs/XipSignAPICalls.swift",
            "Sources/XipSignSDK/XipSignClient.swift",
        ].flatMap { try Document.publicFunctions(in: $0) }
        #expect(calls.sorted() == Document.offered.map(\.id))
    }

    @Test func theSDKsVersionAndAddressAreTheDocuments() {
        #expect(ApiVersion.api == Document.version)
        #expect(ApiVersion.origin == Document.server)
    }

    @Test func eachCallSendsItsRequestAsTheDocumentAsksAndReadsItsExample() async throws {
        for operation in Document.offered {
            StandIn.begin(.of(operation.status, operation.answer, operation.headers))
            let client = try Specs.client(key: operation.credential)
            let read = try await Specs.call(operation.id, client, operation.request)
            try #require(StandIn.seen.count == 1, "\(operation.id)")
            #expect(operation.misfits(of: StandIn.seen[0]) == [], "\(operation.id)")
            #expect(StandIn.seen[0].header("User-Agent") == "xipsign-swift/" + ApiVersion.sdk)
            if let read {
                let written = try CodableHelper().encode(read).get()
                let lost = try Document.lost(from: operation.answer, in: written)
                #expect(lost == [], "\(operation.id)")
            }
        }
    }

    private static func body<Model: Decodable>(_ data: Data) throws -> Model {
        try CodableHelper().decode(Model.self, from: data).get()
    }

    /// One call of each operation, with arguments the document takes and, where it takes a body, the
    /// document's example of it. It answers the model read, or nil where no call is written.
    static func call(
        _ operation: String,
        _ client: XipSignClient,
        _ sent: Data,
        id: String = Answers.id
    ) async throws -> (any Encodable)? {
        let once = Answers.once
        switch operation {
        case "createEnvelope":
            let request: CreateEnvelope = try body(sent)
            return try await client.createEnvelope(idempotencyKey: once, createEnvelope: request)
        case "listEnvelopes":
            return try await client.listEnvelopes(state: .completed, startingAfter: "next", endingBefore: "last", limit: 20)
        case "searchEnvelopes":
            let request: SearchEnvelopes = try body(sent)
            return try await client.searchEnvelopes(searchEnvelopes: request)
        case "getEnvelope":
            return try await client.getEnvelope(id: id)
        case "getSealedCopy":
            return try await client.getSealedCopy(id: id)
        case "voidEnvelope":
            return try await client.voidEnvelope(id: id, idempotencyKey: once)
        case "convertDocument":
            let request: ConvertDocument = try body(sent)
            return try await client.convertDocument(convertDocument: request)
        case "createSigningSession":
            let request: CreateSigningSession = try body(sent)
            return try await client.createSigningSession(id: id, idempotencyKey: once, createSigningSession: request)
        case "createEnvelopeFromTemplate":
            let request: CreateEnvelopeFromTemplate = try body(sent)
            return try await client.createEnvelopeFromTemplate(
                id: id,
                idempotencyKey: once,
                createEnvelopeFromTemplate: request
            )
        case "createDraft":
            let request: CreateDraft = try body(sent)
            return try await client.createDraft(idempotencyKey: once, createDraft: request)
        case "getConnection":
            return try await client.getConnection()
        case "listSigningRequests":
            return try await client.listSigningRequests(startingAfter: "next", endingBefore: "last", limit: 20)
        case "getSigningRequest":
            return try await client.getSigningRequest(id: id)
        case "signSigningRequest":
            let request: SignSigningRequest = try body(sent)
            return try await client.signSigningRequest(id: id, idempotencyKey: once, signSigningRequest: request)
        case "createWebhook":
            let request: CreateWebhook = try body(sent)
            return try await client.createWebhook(idempotencyKey: once, createWebhook: request)
        case "deleteWebhook":
            try await client.deleteWebhook(id: id)
            return nil
        default:
            Issue.record("No call is written for \(operation).")
            return nil
        }
    }

    // A date a request carries, an envelope's expiry, is written as the document's pattern takes it.
    @Test func aDateIsWrittenAsTheDocumentTakesIt() throws {
        let pattern = try #require(Document.pattern(of: "expires_at", in: "CreateEnvelope"))
        let form = try NSRegularExpression(pattern: pattern)
        let envelope = CreateEnvelope(
            title: "t",
            documents: [CreateEnvelopeDocumentsInner(name: "n.pdf", contentType: .applicationSlashPdf, contentBase64: "")],
            recipients: [CreateEnvelopeRecipientsInner(name: "n", email: "n@example.com")],
            expiresAt: Date(timeIntervalSince1970: 1_796_838_131.25)
        )
        let written = try CodableHelper().encode(envelope).get()
        let object = try #require(try JSONSerialization.jsonObject(with: written) as? [String: Any])
        let expiry = try #require(object["expires_at"] as? String)
        let whole = NSRange(expiry.startIndex..., in: expiry)
        #expect(form.firstMatch(in: expiry, range: whole)?.range == whole, "\(expiry)")
    }

    // The document gives every time one pattern, which the SDK reads a time by. It holds a bare day too,
    // a filled date field's, which the SDK reads as the text it is written as and never as a time.
    @Test func everyTimeOfTheDocumentIsOfTheFormTheSDKReads() {
        let patterns = Document.timePatterns
        let read: Set<String> = [DateTimeForm.pattern.replacingOccurrences(of: "[0-9]", with: #"\d"#)]
        #expect(patterns.keys.sorted() == ["date", "date-time"])
        #expect(patterns["date-time"] == read)
    }

    @Test func anApproverAHostAndTheNewFieldsAreSentByTheDocumentsNames() async throws {
        let envelope = CreateEnvelope(
            title: "t",
            documents: [CreateEnvelopeDocumentsInner(name: "n.pdf", contentType: .applicationSlashPdf, contentBase64: "JVBERi0xLjcK")],
            recipients: [
                CreateEnvelopeRecipientsInner(name: "a", email: "a@example.com", role: .approver),
                CreateEnvelopeRecipientsInner(name: "s", email: "s@example.com", hostEmail: "h@example.com"),
            ],
            fields: [
                CreateEnvelopeFieldsInner(kind: .checkbox, recipient: 2, document: 1, page: 1, x: 1, y: 2, width: 3, height: 4),
                CreateEnvelopeFieldsInner(
                    kind: .attachment, recipient: 2, document: 1, page: 1, x: 1, y: 2, width: 3, height: 4,
                    shownWhen: CreateEnvelopeFieldsInnerShownWhen(field: 1, checked: true), label: "Your photo ID"
                ),
            ],
            expiresAt: Date(timeIntervalSinceNow: 14 * 86_400)
        )
        let expected = #"""
            {"title":"t","routing":"in_order",
             "documents":[{"name":"n.pdf","content_type":"application/pdf","content_base64":"JVBERi0xLjcK"}],
             "recipients":[{"name":"a","email":"a@example.com","role":"approver"},
                           {"name":"s","email":"s@example.com","role":"signer","host_email":"h@example.com"}],
             "fields":[{"kind":"checkbox","recipient":2,"document":1,"page":1,"x":1,"y":2,"width":3,"height":4},
                       {"kind":"attachment","recipient":2,"document":1,"page":1,"x":1,"y":2,"width":3,"height":4,
                        "shown_when":{"field":1,"checked":true},"label":"Your photo ID"}]}
            """#
        let sent = try await Self.sentBody {
            try await $0.createEnvelope(idempotencyKey: Answers.once, createEnvelope: envelope)
        }
        #expect(try Self.withoutExpiry(sent) == Document.canonical(Data(expected.utf8)))
    }

    @Test func aHostOfARecipientOfATemplateIsSent() async throws {
        let envelope = CreateEnvelopeFromTemplate(
            title: "t",
            recipients: [
                CreateEnvelopeFromTemplateRecipientsInner(name: "s", email: "s@example.com", hostEmail: "h@example.com"),
            ],
            expiresAt: Date(timeIntervalSinceNow: 14 * 86_400)
        )
        let expected = #"""
            {"title":"t","recipients":[{"name":"s","email":"s@example.com","host_email":"h@example.com"}]}
            """#
        let sent = try await Self.sentBody {
            try await $0.createEnvelopeFromTemplate(
                id: Answers.id, idempotencyKey: Answers.once, createEnvelopeFromTemplate: envelope
            )
        }
        #expect(try Self.withoutExpiry(sent) == Document.canonical(Data(expected.utf8)))
    }

    @Test func aSigningsEntriesAreSentByTheDocumentsNames() async throws {
        let signing = SignSigningRequest(
            fields: [
                SignSigningRequestFieldsInner(field: "01J00000000000000000000001", text: "Jordan Reyes"),
                SignSigningRequestFieldsInner(field: "01J00000000000000000000002", checked: false),
            ],
            timeZone: "America/New_York",
            reference: "task-81"
        )
        let expected = #"""
            {"fields":[{"field":"01J00000000000000000000001","text":"Jordan Reyes"},{"field":"01J00000000000000000000002","checked":false}],
             "time_zone":"America/New_York","reference":"task-81"}
            """#
        let sent = try await Self.sentBody {
            try await $0.signSigningRequest(id: Answers.id, idempotencyKey: Answers.once, signSigningRequest: signing)
        }
        #expect(Document.canonical(sent) == Document.canonical(Data(expected.utf8)))
    }

    @Test func aWebhookCanAskForEveryEventOfTheDocument() async throws {
        #expect(CreateWebhook.Events.allCases.map(\.rawValue).sorted() == Document.webhookTypes)
        let webhook = CreateWebhook(url: "https://hooks.example.com/xipsign", events: [.recipientApproved, .recipientHandedOff])
        let expected = #"""
            {"url":"https://hooks.example.com/xipsign","events":["recipient.approved","recipient.handed_off"]}
            """#
        let sent = try await Self.sentBody {
            try await $0.createWebhook(idempotencyKey: Answers.once, createWebhook: webhook)
        }
        #expect(Document.canonical(sent) == Document.canonical(Data(expected.utf8)))
    }

    /// The body a call sends, the stand-in answering it with a refusal.
    private static func sentBody<Answer>(of call: (XipSignClient) async throws -> Answer) async throws -> Data {
        StandIn.begin(.json(404, Answers.refusal("not_found")))
        let client = try Specs.client()
        _ = await Specs.failure { try await call(client) }
        return try #require(StandIn.seen.first).body
    }

    /// A body without its expiry, whose form `aDateIsWrittenAsTheDocumentTakesIt` checks.
    private static func withoutExpiry(_ body: Data) throws -> String {
        var object = try #require(try JSONSerialization.jsonObject(with: body) as? [String: Any])
        let expiry = object.removeValue(forKey: "expires_at")
        #expect(expiry is String)
        return Document.canonical(try JSONSerialization.data(withJSONObject: object))
    }
}
