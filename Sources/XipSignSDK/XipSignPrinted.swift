import Foundation

// An address an answer holds is its own credential, which reads or opens what it names with no key:
// SealedCopyDownload's url reads the sealed copy, SigningSession's embedUrl opens the signing page as
// its signer and DraftCreated's prepareUrl opens the draft. So `print`, `dump`, a string made of the
// answer and a debugger's description show "*" where it is, and nil where the answer holds none.
// Encoding the answer keeps it, and you read it by its own property.

extension SealedCopyDownload: CustomReflectable, CustomStringConvertible, CustomDebugStringConvertible {
    public var customMirror: Mirror {
        Mirror(self, children: [
            "sizeBytes": sizeBytes, "sha256": sha256, "sealedAt": sealedAt, "url": "*", "expiresAt": expiresAt,
        ])
    }

    public var description: String {
        "SealedCopyDownload(sizeBytes: \(sizeBytes), sha256: \(sha256), sealedAt: \(sealedAt), url: *, "
            + "expiresAt: \(expiresAt))"
    }

    public var debugDescription: String { description }
}

extension SigningSession: CustomReflectable, CustomStringConvertible, CustomDebugStringConvertible {
    public var customMirror: Mirror {
        Mirror(self, children: [
            "id": id, "envelopeId": envelopeId, "recipientId": recipientId, "origin": origin,
            "embedUrl": masked(embedUrl) as Any, "expiresAt": expiresAt,
        ])
    }

    public var description: String {
        "SigningSession(id: \(id), envelopeId: \(envelopeId), recipientId: \(recipientId), origin: \(origin), "
            + "embedUrl: \(masked(embedUrl) ?? "nil"), expiresAt: \(expiresAt))"
    }

    public var debugDescription: String { description }
}

extension DraftCreated: CustomReflectable, CustomStringConvertible, CustomDebugStringConvertible {
    public var customMirror: Mirror {
        Mirror(self, children: ["id": id, "prepareUrl": masked(prepareUrl) as Any, "expiresAt": expiresAt])
    }

    public var description: String {
        "DraftCreated(id: \(id), prepareUrl: \(masked(prepareUrl) ?? "nil"), expiresAt: \(expiresAt))"
    }

    public var debugDescription: String { description }
}

/// "*" for an address an answer holds, and nil where it holds none.
private func masked(_ address: String?) -> String? {
    address.map { _ in "*" }
}
