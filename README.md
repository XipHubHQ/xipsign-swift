# xipsign-swift

XipSign's API for Swift, generated from its OpenAPI document, and a check that each webhook came from
XipSign.

## Send a document

Make a key in the [developer console](https://developer.xipsign.com/console/keys), then:

```swift
import Foundation
import XipSignSDK

func sendADocument() async throws {
    let client = try XipSignClient(apiKey: ProcessInfo.processInfo.environment["XIPSIGN_KEY"] ?? "")
    let pdf = try Data(contentsOf: URL(fileURLWithPath: "Closing agreement.pdf"))

    let envelope = try await client.createEnvelope(
        idempotencyKey: UUID().uuidString,
        createEnvelope: CreateEnvelope(
            title: "Closing agreement, 12 Alder Court",
            documents: [
                CreateEnvelopeDocumentsInner(
                    name: "Closing agreement.pdf",
                    contentType: .applicationSlashPdf,
                    contentBase64: pdf.base64EncodedString()
                ),
            ],
            recipients: [
                CreateEnvelopeRecipientsInner(name: "Jordan Reyes", email: "jordan.reyes@example.com", role: .signer),
            ],
            expiresAt: Date().addingTimeInterval(30 * 24 * 60 * 60)
        )
    )
    print(envelope.id)
}
```

Each method of `XipSignClient` is an operation of the API, named by its operation id, and answers the
result or throws an `ErrorResponse`, whose `refusal` is the API's error.

## Verify a webhook

```swift
import Foundation
import XipSignSDK

func receive(body: Data, headers: [String: String]) throws -> WebhookEvent {
    try verifyWebhook(
        body: body,
        headers: headers,
        secrets: [ProcessInfo.processInfo.environment["XIPSIGN_WEBHOOK_SECRET"] ?? ""]
    )
}
```

It answers the event, or throws a `WebhookVerificationError` whose `reason` says why.
