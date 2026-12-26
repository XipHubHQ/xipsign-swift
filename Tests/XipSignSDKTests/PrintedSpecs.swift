import Foundation
import Testing

@testable import XipSignSDK

/// An address an answer holds opens what it names with no key, and a webhook's secret signs what is
/// posted to it, so printing shows neither.
struct PrintedSpecs {
    private static let download = #"""
        {"url":"\#(Answers.address)","expires_at":"2026-12-10T21:30:00.000Z","size_bytes":268944,
         "sha256":"b94cc0acc17748a2b516a645780876841f2cb373d1c575770747a6440770781d","sealed_at":"2026-12-10T21:12:16.000Z"}
        """#

    private static let session = #"""
        {"id":"s","envelope_id":"e","recipient_id":"r","origin":"https://app.example.com",
         "embed_url":"\#(Answers.address)","expires_at":"2026-12-10T14:32:11.000Z"}
        """#

    private static let draft = #"""
        {"id":"d","prepare_url":"\#(Answers.address)","expires_at":"2026-12-10T14:58:40.000Z"}
        """#

    private static let request = #"""
        {"envelope":{"id":"e","title":"t","status":"sent","expires_at":"2027-01-09T14:02:11.000Z"},
         "sender":{"name":"Larkmoor Title"},
         "recipient":{"id":"r","order":1,"name":"Jordan Reyes","email":"jordan.reyes@example.com","role":"signer",
                      "status":"pending"},
         "documents":[{"id":"d","name":"a.pdf","content_type":"application/pdf","size_bytes":1,"sha256":"a",
                       "link":{"url":"\#(Answers.address)","expires_at":"2026-12-10T21:30:00.000Z"}}],
         "fields":[],"filled":[]}
        """#

    private static let secret = "whsec_" + String(repeating: "E", count: 43) + "="

    private static let webhook = #"""
        {"id":"w","url":"https://hooks.example.com/xipsign","events":["envelope.completed"],
         "created_at":"2026-12-10T14:02:11.000Z","secret":"\#(PrintedSpecs.secret)"}
        """#

    private static func ways(of value: Any) -> [String] {
        var printed = ""
        print(value, to: &printed)
        var debugPrinted = ""
        debugPrint(value, to: &debugPrinted)
        var dumped = ""
        dump(value, to: &dumped)
        return [printed, debugPrinted, dumped, String(describing: value), String(reflecting: value)]
    }

    private static func read<Model: Decodable>(_ text: String) throws -> Model {
        try CodableHelper().decode(Model.self, from: Data(text.utf8)).get()
    }

    @Test func aSealedCopysDownloadPrintsNoAddressAndStillHoldsIt() throws {
        let download: SealedCopyDownload = try Self.read(Self.download)
        for text in Self.ways(of: download) + Self.ways(of: [download]) {
            #expect(!text.contains("example-address"))
            #expect(text.contains("*"))
        }
        #expect(download.url == Answers.address)
    }

    @Test func aSigningSessionPrintsNoAddressAndStillHoldsIt() throws {
        let session: SigningSession = try Self.read(Self.session)
        for text in Self.ways(of: session) + Self.ways(of: [session]) {
            #expect(!text.contains("example-address"))
            #expect(text.contains("*"))
        }
        #expect(session.embedUrl == Answers.address)
    }

    @Test func aDraftPrintsNoAddressAndStillHoldsIt() throws {
        let draft: DraftCreated = try Self.read(Self.draft)
        for text in Self.ways(of: draft) + Self.ways(of: [draft]) {
            #expect(!text.contains("example-address"))
            #expect(text.contains("*"))
        }
        #expect(draft.prepareUrl == Answers.address)
    }

    @Test func aSessionAndADraftAnsweredAgainPrintTheirAddressAsNil() throws {
        let null = "\"\(Answers.address)\""
        let session: SigningSession = try Self.read(Self.session.replacingOccurrences(of: null, with: "null"))
        let draft: DraftCreated = try Self.read(Self.draft.replacingOccurrences(of: null, with: "null"))
        for text in Self.ways(of: session) + Self.ways(of: draft) {
            #expect(!text.contains("*"))
            #expect(text.contains("nil"))
        }
    }

    @Test func aSigningRequestPrintsNoDocumentsAddressAndStillHoldsIt() throws {
        let request: SigningRequest = try Self.read(Self.request)
        let link = try #require(request.documents.first?.link)
        for text in Self.ways(of: request) + Self.ways(of: link) {
            #expect(!text.contains("example-address"))
            #expect(text.contains("*"))
        }
        #expect(link.url == Answers.address)
    }

    @Test func aWebhookMadePrintsNoSecretAndStillHoldsIt() throws {
        let webhook: WebhookCreated = try Self.read(Self.webhook)
        for text in Self.ways(of: webhook) + Self.ways(of: [webhook]) {
            #expect(!text.contains(Self.secret))
            #expect(text.contains("*"))
        }
        #expect(webhook.secret == Self.secret)
    }

    @Test func aWebhookAnsweredAgainPrintsItsSecretAsNil() throws {
        let again: WebhookCreated = try Self.read(
            Self.webhook.replacingOccurrences(of: "\"\(Self.secret)\"", with: "null")
        )
        for text in Self.ways(of: again) {
            #expect(!text.contains("*"))
            #expect(text.contains("nil"))
        }
    }

    @Test func aClientPrintsNoKey() throws {
        let client = try XipSignClient(apiKey: Answers.key)
        for text in Self.ways(of: client) + Self.ways(of: client.configuration) {
            #expect(!text.contains(Answers.key))
        }
    }
}
