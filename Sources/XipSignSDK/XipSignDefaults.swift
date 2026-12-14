import Foundation

// The SDK's defaults and bounds: the one place each is set, which the code and its specs read.

extension XipSignClient {
    /// The seconds a call may take, unless the client is given its own.
    public static let timeoutSeconds: TimeInterval = 90

    /// The most seconds a call may take, whatever the client is given: a week, Foundation's own
    /// default for a whole call. Linux's Foundation counts a timeout's milliseconds in an Int, and a
    /// week's fit one of 32 bits.
    static let longestTimeoutSeconds: TimeInterval = 604_800
}

/// How far a webhook's webhook-timestamp may be from now, either way, in seconds, for `verifyWebhook`
/// to take it, unless it is given its own: Standard Webhooks' five minutes.
public let webhookToleranceSeconds = 300

/// Where a key is made: the developer console's Keys, which the message for a missing key names.
let apiKeysURL = "https://developer.xipsign.com/console/keys"
