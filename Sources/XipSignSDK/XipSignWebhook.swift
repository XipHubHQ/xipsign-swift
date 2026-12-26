import Crypto
import Foundation

// The check that a webhook came from XipSign: Standard Webhooks' v1 signature, the base64
// HMAC-SHA256, under your signing secret, of the request's webhook-id, a dot, its webhook-timestamp, a
// dot and its body as it came. Each signature is compared by HMAC's isValidAuthenticationCode, in
// constant time. testdata/webhooks.json holds the cases it is held to, which another language's check
// can read as they are.

/// What a signing secret starts with, before the base64 of its key.
private let webhookSecretPrefix = Array("whsec_".utf8)

/// The version of the scheme each signature this check takes starts with.
private let webhookSignatureVersion = Array("v1".utf8)

/// Why `verifyWebhook` refused a request.
public enum WebhookVerificationReason: String, Sendable, CaseIterable {
    /// No secret was given, or one isn't whsec_ and the base64 of a key.
    case secretInvalid = "secret_invalid"
    /// The tolerance given is less than 0.
    case toleranceInvalid = "tolerance_invalid"
    /// The request has no webhook-id, webhook-timestamp or webhook-signature.
    case headersMissing = "headers_missing"
    /// webhook-timestamp isn't a count of whole seconds.
    case timestampInvalid = "timestamp_invalid"
    /// webhook-timestamp is further from now than the tolerance.
    case timestampOutsideTolerance = "timestamp_outside_tolerance"
    /// The body, signed, isn't an event.
    case bodyInvalid = "body_invalid"
    /// No v1 signature in webhook-signature is the request's under any secret given.
    case signatureMismatch = "signature_mismatch"
}

/// What `verifyWebhook` throws where it refuses a request: one message, with `reason` saying why.
public struct WebhookVerificationError: Error, Sendable, Equatable, CustomStringConvertible, LocalizedError {
    /// Why the request wasn't taken.
    public let reason: WebhookVerificationReason

    /// The one message, whatever the reason.
    public var description: String { Messages.webhookUnverified }

    public var errorDescription: String? { description }
}

/// Answers the event a webhook carries, once its signature is XipSign's under one of your secrets and
/// its webhook-timestamp is no further from now than the tolerance. Otherwise it throws a
/// `WebhookVerificationError`. Take each event once: XipSign sends one that isn't taken again, with
/// the same webhook-id.
///
/// - Parameters:
///   - body: the request's body as it came: a body parsed as JSON and written again isn't the one
///     XipSign signed
///   - headers: the request's headers, their names in any case
///   - secrets: the webhook's signing secret, whsec_..., or each of them while you hold two
///   - toleranceSeconds: how far the request's webhook-timestamp may be from now, either way, 0 or
///     more: `webhookToleranceSeconds` unless you give your own
public func verifyWebhook(
    body: Data,
    headers: [String: String],
    secrets: [String],
    toleranceSeconds: Int = webhookToleranceSeconds
) throws(WebhookVerificationError) -> WebhookEvent {
    try verifyWebhook(at: Date(), body: body, headers: headers, secrets: secrets, toleranceSeconds: toleranceSeconds)
}

/// The check, at the instant `now`: the secrets, the tolerance, the headers, the timestamp and how far
/// it is from now, the signature, then the event, in that order, each refusal its reason.
func verifyWebhook(
    at now: Date,
    body: Data,
    headers: [String: String],
    secrets: [String],
    toleranceSeconds: Int
) throws(WebhookVerificationError) -> WebhookEvent {
    guard let keys = keys(of: secrets) else {
        throw WebhookVerificationError(reason: .secretInvalid)
    }
    guard toleranceSeconds >= 0 else {
        throw WebhookVerificationError(reason: .toleranceInvalid)
    }
    let id = header("webhook-id", in: headers)
    let timestamp = header("webhook-timestamp", in: headers)
    let signatures = header("webhook-signature", in: headers)
    guard !id.isEmpty, !timestamp.isEmpty, !signatures.isEmpty else {
        throw WebhookVerificationError(reason: .headersMissing)
    }
    // Whole seconds, in digits alone.
    guard timestamp.allSatisfy({ (UInt8(ascii: "0")...UInt8(ascii: "9")).contains($0) }) else {
        throw WebhookVerificationError(reason: .timestampInvalid)
    }
    // A count of seconds past Int64 is digits too, and as far from now as a count can be.
    let nowSeconds = Int64(now.timeIntervalSince1970.rounded(.down))
    guard let seconds = Int64(String(decoding: timestamp, as: UTF8.self)),
          (nowSeconds - seconds).magnitude <= UInt64(toleranceSeconds)
    else {
        throw WebhookVerificationError(reason: .timestampOutsideTolerance)
    }
    var signed = Data(id)
    signed.append(UInt8(ascii: "."))
    signed.append(contentsOf: timestamp)
    signed.append(UInt8(ascii: "."))
    signed.append(body)
    guard signedByAny(keys: keys, header: signatures, signed: signed) else {
        throw WebhookVerificationError(reason: .signatureMismatch)
    }
    guard case let .success(event) = CodableHelper().decode(WebhookEvent.self, from: body) else {
        throw WebhookVerificationError(reason: .bodyInvalid)
    }
    return event
}

/// The HMAC key of each secret given, or nil where none is given or one isn't whsec_ and the base64
/// of a key.
private func keys(of secrets: [String]) -> [SymmetricKey]? {
    guard !secrets.isEmpty else {
        return nil
    }
    var keys: [SymmetricKey] = []
    for secret in secrets {
        let text = Array(secret.utf8)
        guard text.starts(with: webhookSecretPrefix),
              let key = base64Bytes(text[webhookSecretPrefix.count...]),
              !key.isEmpty
        else {
            return nil
        }
        keys.append(SymmetricKey(data: key))
    }
    return keys
}

/// A header's values, by its name in any case, joined by spaces in the order of the names as
/// written, or none where the request has none.
private func header(_ name: String, in headers: [String: String]) -> [UInt8] {
    let values = headers
        .filter { $0.key.lowercased() == name }
        .sorted { Array($0.key.utf8).lexicographicallyPrecedes(Array($1.key.utf8)) }
        .map { Array($0.value.utf8) }
    return Array(values.joined(separator: [UInt8(ascii: " ")]))
}

/// Whether any v1 signature in the header is the HMAC of signed under any of the keys.
private func signedByAny(keys: [SymmetricKey], header: [UInt8], signed: Data) -> Bool {
    for entry in header.split(separator: UInt8(ascii: " "), omittingEmptySubsequences: false) {
        guard let comma = entry.firstIndex(of: UInt8(ascii: ",")),
              entry[..<comma].elementsEqual(webhookSignatureVersion),
              let signature = base64Bytes(entry[entry.index(after: comma)...])
        else {
            continue
        }
        if keys.contains(where: { HMAC<SHA256>.isValidAuthenticationCode(signature, authenticating: signed, using: $0) }) {
            return true
        }
    }
    return false
}

/// The bytes text holds in standard, padded base64, or nil where it isn't.
private func base64Bytes(_ text: ArraySlice<UInt8>) -> Data? {
    let letters = text.prefix { byte in
        switch byte {
        case UInt8(ascii: "A")...UInt8(ascii: "Z"), UInt8(ascii: "a")...UInt8(ascii: "z"),
             UInt8(ascii: "0")...UInt8(ascii: "9"), UInt8(ascii: "+"), UInt8(ascii: "/"):
            return true
        default:
            return false
        }
    }
    let padding = text[letters.endIndex...]
    guard text.count % 4 == 0, padding.count <= 2, padding.allSatisfy({ $0 == UInt8(ascii: "=") }) else {
        return nil
    }
    return Data(base64Encoded: Data(text))
}

extension WebhookEvent {
    /// The recipient a recipient.signed, recipient.approved or recipient.handed_off event is about:
    /// nil in every other event.
    public var recipientId: String? { data.recipientId }
}
