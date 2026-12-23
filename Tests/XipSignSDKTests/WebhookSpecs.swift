import Crypto
import Foundation
import Testing

@testable import XipSignSDK

/// A case of testdata/webhooks.json, which every SDK's check is held to: a request, the instant it is
/// checked at, and the event it carries or the reason it is refused.
struct WebhookCase: Decodable, Sendable, CustomTestStringConvertible {
    struct Event: Decodable, Sendable {
        let id: String
        let type: String
    }

    let name: String
    let secrets: [String]
    let headers: [String: String]
    let body: String
    let now: Int64
    let toleranceSeconds: Int?
    let event: Event?
    let reason: String?

    enum CodingKeys: String, CodingKey {
        case name, secrets, headers, body, now, event, reason
        case toleranceSeconds = "tolerance_seconds"
    }

    var testDescription: String { name }

    private struct File: Decodable {
        let cases: [WebhookCase]
    }

    static let all: [WebhookCase] = {
        let file = Document.repository.appendingPathComponent("testdata/webhooks.json")
        guard let data = try? Data(contentsOf: file), let read = try? JSONDecoder().decode(File.self, from: data) else {
            preconditionFailure("testdata/webhooks.json could not be read.")
        }
        return read.cases
    }()
}

struct WebhookSpecs {
    @Test("Each case is taken, or refused for its reason", arguments: WebhookCase.all)
    func eachCase(_ given: WebhookCase) {
        do throws(WebhookVerificationError) {
            let event = try verifyWebhook(
                at: Date(timeIntervalSince1970: TimeInterval(given.now)),
                body: Data(given.body.utf8),
                headers: given.headers,
                secrets: given.secrets,
                toleranceSeconds: given.toleranceSeconds ?? webhookToleranceSeconds
            )
            #expect(given.reason == nil, "Taken where it is refused for \(given.reason ?? "")")
            #expect(event.id == given.event?.id)
            #expect(event.type == given.event?.type)
        } catch {
            #expect(error.reason.rawValue == given.reason)
        }
    }

    @Test func theCasesHoldEveryReasonAndNoOther() {
        let reasons = Set(WebhookCase.all.compactMap(\.reason))
        #expect(reasons == Set(WebhookVerificationReason.allCases.map(\.rawValue)))
    }

    @Test func eachRefusalSaysOneThingAndHoldsNothingOfTheRequest() {
        for given in WebhookCase.all where given.reason != nil {
            do throws(WebhookVerificationError) {
                _ = try verifyWebhook(
                    at: Date(timeIntervalSince1970: TimeInterval(given.now)),
                    body: Data(given.body.utf8),
                    headers: given.headers,
                    secrets: given.secrets,
                    toleranceSeconds: given.toleranceSeconds ?? webhookToleranceSeconds
                )
            } catch {
                #expect(error.description == Messages.webhookUnverified)
                var dumped = ""
                dump(error, to: &dumped)
                for held in given.secrets + Array(given.headers.values) where held.count > 2 {
                    #expect(!dumped.contains(held), "\(given.name)")
                }
            }
        }
    }

    @Test func theCheckAtNowTakesTheSecretsAndTheToleranceItIsGiven() {
        let given = WebhookCase.all[0]
        let body = Data(given.body.utf8)
        do throws(WebhookVerificationError) {
            _ = try verifyWebhook(body: body, headers: given.headers, secrets: [])
            Issue.record("Taken with no secret.")
        } catch {
            #expect(error.reason == .secretInvalid)
        }
        do throws(WebhookVerificationError) {
            _ = try verifyWebhook(body: body, headers: given.headers, secrets: given.secrets, toleranceSeconds: -1)
            Issue.record("Taken with a tolerance below 0.")
        } catch {
            #expect(error.reason == .toleranceInvalid)
        }
    }

    // An event whose envelope leaves out a member it must hold that may be null, as its sealed copy,
    // isn't an event: the check refuses it as body_invalid, where the same event whole is taken. Each is
    // signed as XipSign signs a request, under a taken case's secret, at its instant.
    @Test(
        "An event that leaves out a member it must hold that may be null is refused as body_invalid",
        arguments: Document.mayBeNull(inSchema: "WebhookEvent")
    )
    func anEventThatLeavesOutAMemberThatMayBeNullIsRefused(path: [String]) throws {
        let given = try #require(WebhookCase.all.first { $0.reason == nil && $0.toleranceSeconds == nil })
        let event = try JSONSerialization.jsonObject(with: Data(given.body.utf8))
        try #require(!Document.values(at: path, in: event).isEmpty, "The case's event doesn't hold it.")
        let bodies: [(Any, Bool)] = [(event, true), (Document.changing(path, in: event, toNull: false), false)]
        for (body, taken) in bodies {
            let data = try JSONSerialization.data(withJSONObject: body)
            let headers = try Self.headers(signing: data, as: given)
            do throws(WebhookVerificationError) {
                _ = try verifyWebhook(
                    at: Date(timeIntervalSince1970: TimeInterval(given.now)),
                    body: data,
                    headers: headers,
                    secrets: given.secrets,
                    toleranceSeconds: webhookToleranceSeconds
                )
                #expect(taken, "Taken with \(path.joined(separator: ".")) left out.")
            } catch {
                #expect(!taken && error.reason == .bodyInvalid, "Refused for \(error.reason.rawValue).")
            }
        }
    }

    @Test("Each event the document sends a webhook is taken", arguments: Document.webhookTypes)
    func eachEventOfTheDocumentIsTaken(type: String) throws {
        let event = try Self.taken(Document.webhookExample(type))
        #expect(event.type == type)
    }

    @Test(
        "A recipient's event names the recipient it is about",
        arguments: ["recipient.signed", "recipient.approved", "recipient.handed_off"]
    )
    func aRecipientsEventNamesItsRecipient(type: String) throws {
        let event = try Self.taken(Document.webhookExample(type))
        let recipient = try #require(event.data.recipientId)
        #expect(event.data.recipients.contains { $0.id == recipient })
    }

    @Test(
        "An envelope's event names no recipient",
        arguments: ["envelope.completed", "envelope.declined", "envelope.expired", "envelope.voided"]
    )
    func anEnvelopesEventNamesNoRecipient(type: String) throws {
        let event = try Self.taken(Document.webhookExample(type))
        #expect(event.data.recipientId == nil)
    }

    // An event of a type added later, with a role, a status and members this SDK knows none of, is taken.
    @Test func anEventAddedLaterIsTaken() throws {
        let example = try JSONSerialization.jsonObject(with: Document.webhookExample("recipient.signed"))
        var event = try #require(example as? [String: Any])
        var data = try #require(event["data"] as? [String: Any])
        var recipients = try #require(data["recipients"] as? [[String: Any]])
        recipients[0]["role"] = "witness"
        recipients[0]["status"] = "watching"
        recipients[0]["seat"] = 2
        data["recipients"] = recipients
        data["status"] = "archived"
        event["data"] = data
        event["type"] = "recipient.watched"
        event["livemode"] = false

        let taken = try Self.taken(try JSONSerialization.data(withJSONObject: event))
        #expect(taken.type == "recipient.watched")
        #expect(taken.data.status == "archived")
        #expect(taken.data.recipients.first?.role == "witness")
        #expect(taken.data.recipients.first?.status == "watching")
    }

    /// The event the check takes from a body signed under a taken case's secret, at its instant.
    private static func taken(_ body: Data) throws -> WebhookEvent {
        let given = try #require(WebhookCase.all.first { $0.reason == nil && $0.toleranceSeconds == nil })
        return try verifyWebhook(
            at: Date(timeIntervalSince1970: TimeInterval(given.now)),
            body: body,
            headers: try headers(signing: body, as: given),
            secrets: given.secrets,
            toleranceSeconds: webhookToleranceSeconds
        )
    }

    /// A case's headers, its signature made again for `body` under its first secret, as XipSign signs a
    /// request: the base64 HMAC-SHA256 of its webhook-id, a dot, its webhook-timestamp, a dot and the body.
    private static func headers(signing body: Data, as given: WebhookCase) throws -> [String: String] {
        let secret = try #require(given.secrets.first)
        let key = try #require(Data(base64Encoded: String(secret.dropFirst("whsec_".count))))
        var headers = given.headers
        let id = try #require(headers["webhook-id"])
        let timestamp = try #require(headers["webhook-timestamp"])
        var signed = Data("\(id).\(timestamp).".utf8)
        signed.append(body)
        let code = HMAC<SHA256>.authenticationCode(for: signed, using: SymmetricKey(data: key))
        headers["webhook-signature"] = "v1," + Data(code).base64EncodedString()
        return headers
    }
}
