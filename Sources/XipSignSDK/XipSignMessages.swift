// The SDK's own messages, each what happened and what to do. Their text never holds a key, a secret,
// a signature or any of an answer.
enum Messages {
    /// `XipSignError.noAPIKey`'s: the client was given no key a request can carry.
    static let apiKeyMissing = "XipSign needs your API key: XipSignClient(apiKey:). Make one at \(apiKeysURL)."

    /// `XipSignError.notHTTPS`'s: baseURL named an address the key would go to in the clear.
    static let notHTTPS = "baseURL needs an https address."

    /// `XipSignError.notJSON`'s: a request's Content-Type, the developer's own, is none the generated
    /// code encodes.
    static let notJSON = "A request's Content-Type needs to be application/json."

    /// `XipSignError.unreadableAnswer`'s: a call's answer can't be read as the API's.
    static let answerUnreadable = "The answer couldn't be read."

    /// `WebhookVerificationError`'s: `verifyWebhook` was given a request XipSign didn't sign with your
    /// secret.
    static let webhookUnverified = "XipSign couldn't verify this webhook. Don't act on it."
}
