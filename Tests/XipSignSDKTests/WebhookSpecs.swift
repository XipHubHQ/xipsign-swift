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
}
