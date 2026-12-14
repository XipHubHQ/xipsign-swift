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
