import Foundation
import XipSignSDK

func receive(body: Data, headers: [String: String]) throws -> WebhookEvent {
    try verifyWebhook(
        body: body,
        headers: headers,
        secrets: [ProcessInfo.processInfo.environment["XIPSIGN_WEBHOOK_SECRET"] ?? ""]
    )
}
