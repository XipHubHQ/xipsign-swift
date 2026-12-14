import Foundation

/// What the SDK itself says: where a client can't be made, where a request isn't JSON, or where an
/// answer can't be read. It holds a line of words and nothing else: no request, no answer and no
/// cause, since any of them may hold the API key or an address that opens a document. A call that
/// gets no answer fails with the system's `URLError` instead.
public struct XipSignError: Error, Sendable, Equatable, CustomStringConvertible, LocalizedError {
    public let description: String

    public var errorDescription: String? { description }

    /// What making a `XipSignClient` throws where it is given no key a request can carry.
    public static let noAPIKey = XipSignError(description: Messages.apiKeyMissing)

    /// What making a `XipSignClient` throws where the base URL is neither https nor http on localhost.
    public static let notHTTPS = XipSignError(description: Messages.notHTTPS)

    /// What a call of `XipSignAPI` fails with, sending nothing, where its request's Content-Type, from
    /// customHeaders or addHeader, isn't JSON.
    public static let notJSON = XipSignError(description: Messages.notJSON)

    /// What a call fails with where an answer came and can't be read as the API's.
    public static let unreadableAnswer = XipSignError(description: Messages.answerUnreadable)
}
