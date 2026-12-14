import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Calls XipSign's API with your API key, made in the developer console. Each request to the API
/// carries the key as a bearer token and names `ApiVersion.api` in its Xip-Version header. A call that
/// makes something takes the Idempotency-Key you make; the client makes up none. No redirect is
/// followed, and no call is made again for you.
///
/// A call that fails throws an `ErrorResponse`. Where the API refused it, `refusal` is what the API
/// said, whose code is the one to branch on.
public final class XipSignClient: Sendable {
    let configuration: XipSignConfiguration

    /// Makes a client from your API key.
    ///
    /// - Parameters:
    ///   - apiKey: your API key
    ///   - baseURL: where the API answers, https://api.xipsign.com unless you name another. Your key
    ///     is sent to that address alone, over https, or over http on localhost.
    ///   - timeout: the seconds a call may take
    /// - Throws: `XipSignError.noAPIKey` where the key is empty or holds a character a header can't
    ///   carry, and `XipSignError.notHTTPS` where the base URL is neither https nor http on localhost.
    public convenience init(
        apiKey: String,
        baseURL: URL? = nil,
        timeout: TimeInterval = XipSignClient.timeoutSeconds
    ) throws(XipSignError) {
        try self.init(apiKey: apiKey, baseURL: baseURL, timeout: timeout, standIn: [])
    }

    /// - Parameter standIn: the protocol classes the client's session sends through in place of the
    ///   network, which the specs give.
    init(
        apiKey: String,
        baseURL: URL?,
        timeout: TimeInterval,
        standIn: [AnyClass]
    ) throws(XipSignError) {
        // A header carries a key that is printable ASCII with no space, whole.
        guard !apiKey.isEmpty, apiKey.unicodeScalars.allSatisfy({ (0x21...0x7E).contains($0.value) }) else {
            throw XipSignError.noAPIKey
        }
        let base = try XipSignClient.address(baseURL)
        configuration = XipSignConfiguration(
            base: base, key: apiKey, timeout: XipSignClient.callSeconds(timeout), standIn: standIn
        )
    }

    /// The seconds a call may take, rounded up to whole seconds and held from 1 to
    /// `longestTimeoutSeconds`, which a value that isn't finite takes. Linux's Foundation makes its
    /// timer from an Int of the milliseconds, which stops the app where the seconds aren't finite or
    /// are too many, and times a call out at once where they're under 1.
    static func callSeconds(_ timeout: TimeInterval) -> TimeInterval {
        guard timeout.isFinite else {
            return longestTimeoutSeconds
        }
        return min(max(timeout.rounded(.up), 1), longestTimeoutSeconds)
    }

    /// Where a client calls, one slash at its end gone: https, or http on this machine, by its name
    /// or a loopback address written out, so that no name is looked up.
    static func address(_ baseURL: URL?) throws(XipSignError) -> String {
        guard let baseURL else {
            return ApiVersion.origin
        }
        var given = baseURL.absoluteString
        if given.hasSuffix("/") {
            given.removeLast()
        }
        guard let parts = URLComponents(string: given), let host = parts.host, !host.isEmpty else {
            throw XipSignError.notHTTPS
        }
        let scheme = parts.scheme?.lowercased()
        if scheme == "https" || (scheme == "http" && isLoopback(host)) {
            return given
        }
        throw XipSignError.notHTTPS
    }

    private static func isLoopback(_ host: String) -> Bool {
        if host == "localhost" || host == "::1" || host == "[::1]" {
            return true
        }
        let parts = host.split(separator: ".", omittingEmptySubsequences: false)
        return parts.count == 4 && parts.first == "127" && parts.allSatisfy { UInt8($0) != nil }
    }

    /// Every call goes through here, so that nothing a failure holds is more than its caller may see.
    func call<Answer>(
        _ operation: () async throws(ErrorResponse) -> Answer
    ) async throws(ErrorResponse) -> Answer {
        do throws(ErrorResponse) {
            return try await operation()
        } catch {
            throw configuration.failing(error)
        }
    }
}

extension ErrorResponse {
    /// What the API said where it refused the call: its code, which is the one to branch on, and its
    /// details; nil where the error is no refusal of the API's, as where no answer came.
    public var refusal: ApiErrorObject? {
        guard case let .error(_, data?, _, cause) = self,
              let builder = cause as? DecodableRequestBuilderError,
              case .unsuccessfulHTTPStatusCode = builder,
              case let .success(body) = CodableHelper().decode(ApiError.self, from: data)
        else {
            return nil
        }
        return body.error
    }
}
