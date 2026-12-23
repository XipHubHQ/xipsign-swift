import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Calls XipSign's API with one credential: your API key, made in the developer console, or the access
/// token of an app a person connected to their organization, which the calls for connected apps take.
/// Each request to the API carries it as a bearer token and names `ApiVersion.api` in its Xip-Version
/// header. A call that makes something takes the Idempotency-Key you make; the client makes up none.
/// No redirect is followed, and no call is made again for you.
///
/// A call that fails throws an `ErrorResponse`. Where the API refused it, `refusal` is what the API
/// said, whose code is the one to branch on.
public final class XipSignClient: Sendable {
    let configuration: XipSignConfiguration

    /// Reads a variable of the environment, as libcurl does at each request it sends.
    private let environment: @Sendable (String) -> String?

    /// Makes a client from your API key, or from a connected app's access token.
    ///
    /// - Parameters:
    ///   - apiKey: your API key, made in the developer console, or the access token of an app a person
    ///     connected to their organization, which the calls for connected apps take
    ///   - baseURL: where the API answers, https://api.xipsign.com unless you name another. Your key or
    ///     token is sent to that address alone, over https, or over http on localhost while no proxy is
    ///     set for http.
    ///   - timeout: the seconds a call may take
    /// - Throws: `XipSignError.noAPIKey` where the key is empty or holds a character a header can't
    ///   carry, and `XipSignError.notHTTPS` where the base URL is neither https nor http on localhost,
    ///   or is http while `http_proxy`, `all_proxy` or `ALL_PROXY` is set.
    public convenience init(
        apiKey: String,
        baseURL: URL? = nil,
        timeout: TimeInterval = XipSignClient.timeoutSeconds
    ) throws(XipSignError) {
        try self.init(
            apiKey: apiKey,
            baseURL: baseURL,
            timeout: timeout,
            standIn: [],
            environment: { name in getenv(name).map { String(cString: $0) } }
        )
    }

    /// - Parameters:
    ///   - standIn: the protocol classes the client's session sends through in place of the
    ///     network, which the specs give.
    ///   - environment: reads a variable of the environment, which the specs give.
    init(
        apiKey: String,
        baseURL: URL?,
        timeout: TimeInterval,
        standIn: [AnyClass],
        environment: @escaping @Sendable (String) -> String?
    ) throws(XipSignError) {
        // A header carries a key that is printable ASCII with no space, whole.
        guard !apiKey.isEmpty, apiKey.unicodeScalars.allSatisfy({ (0x21...0x7E).contains($0.value) }) else {
            throw XipSignError.noAPIKey
        }
        let base = try XipSignClient.address(baseURL, environment: environment)
        configuration = XipSignConfiguration(
            base: base, key: apiKey, timeout: XipSignClient.callSeconds(timeout), standIn: standIn
        )
        self.environment = environment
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
    /// or a loopback address written out, so that no name is looked up, while no proxy is set for
    /// http.
    static func address(_ baseURL: URL?, environment: (String) -> String?) throws(XipSignError) -> String {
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
        if scheme == "https" || (scheme == "http" && isLoopback(host) && !proxied(environment)) {
            return given
        }
        throw XipSignError.notHTTPS
    }

    /// The variables libcurl, which Linux's Foundation sends each request through with no proxy of
    /// its own, takes a proxy for an http address from, at each request: a proxy there would be sent
    /// the key in the clear. libcurl reads `no_proxy` too, which the SDK doesn't, so that it refuses
    /// wherever a proxy may be used.
    private static let proxyVariables = ["http_proxy", "all_proxy", "ALL_PROXY"]

    /// Whether a proxy is set for http, as libcurl reads one: a variable set and not empty.
    private static func proxied(_ environment: (String) -> String?) -> Bool {
        proxyVariables.contains { environment($0)?.isEmpty == false }
    }

    private static func isLoopback(_ host: String) -> Bool {
        if host == "localhost" || host == "::1" || host == "[::1]" {
            return true
        }
        let parts = host.split(separator: ".", omittingEmptySubsequences: false)
        return parts.count == 4 && parts.first == "127" && parts.allSatisfy { UInt8($0) != nil }
    }

    /// Every call goes through here, so that nothing a failure holds is more than its caller may see.
    /// A call to an http address fails with `XipSignError.notHTTPS`, unsent, where a proxy has been
    /// set for http since the client was made.
    func call<Answer>(
        _ operation: () async throws(ErrorResponse) -> Answer
    ) async throws(ErrorResponse) -> Answer {
        if configuration.overHTTP && XipSignClient.proxied(environment) {
            // -1 is the status the generated code gives a call that got no answer.
            throw ErrorResponse.error(-1, nil, nil, XipSignError.notHTTPS)
        }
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
