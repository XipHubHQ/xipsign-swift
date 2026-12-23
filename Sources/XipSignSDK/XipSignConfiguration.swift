import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Answers a redirect with none, so that the response is the answer and the request goes nowhere
/// else.
final class NoRedirects: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest,
        completionHandler: @escaping @Sendable (URLRequest?) -> Void
    ) {
        completionHandler(nil)
    }
}

/// The generated settings, made for one client: its address, a session of the SDK's own, and the
/// builder of each request. Each call of `XipSignAPI` takes it as its `apiConfiguration`.
final class XipSignConfiguration: XipSignSDKAPIConfiguration, @unchecked Sendable {
    /// The session every request of this client goes through: ephemeral, with no cache, no cookies
    /// and no stored credentials, and following no redirect. It is the SDK's own, and the app's
    /// shared session is never used.
    let session: URLSession

    /// Whether the client calls an http address, which can only be one on this machine.
    let overHTTP: Bool

    /// The seconds a call may take, which its `Deadline` holds it to.
    let timeout: TimeInterval

    /// - Parameter standIn: the protocol classes a session sends through in place of the network,
    ///   which the specs give.
    init(base: String, key: String, timeout: TimeInterval, standIn: [AnyClass] = []) {
        let overHTTP = URLComponents(string: base)?.scheme?.lowercased() == "http"
        self.overHTTP = overHTTP
        self.timeout = timeout
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        configuration.urlCredentialStorage = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        // The first is the longest wait between two pieces of data, the second the whole call, which
        // Linux's Foundation doesn't read: each call's `Deadline` holds it there.
        configuration.timeoutIntervalForRequest = timeout
        configuration.timeoutIntervalForResource = timeout
        // A call to http, on this machine, goes through no proxy the system names, which would be sent
        // the key in the clear. Apple's Foundation reads this; Linux's doesn't, and there the client
        // refuses http while the environment names a proxy.
        if overHTTP {
            configuration.connectionProxyDictionary = [:]
        }
        if !standIn.isEmpty {
            configuration.protocolClasses = standIn
        }
        session = URLSession(configuration: configuration, delegate: NoRedirects(), delegateQueue: nil)
        super.init(
            basePath: base,
            requestBuilderFactory: XipSignRequestBuilderFactory(),
            // A queue of its own: the main queue answers only where something runs it.
            apiResponseQueue: DispatchQueue(label: "com.xipsign.sdk.answers"),
            interceptor: XipSignSigner(key: key, base: base)
        )
        // CodableHelper makes each of its coders when it's first read, with no lock, and a client's
        // calls can run at once: both are read here, before any call.
        _ = codableHelper.jsonEncoder
        _ = codableHelper.jsonDecoder
    }

    deinit {
        session.finishTasksAndInvalidate()
    }

    /// What a call fails with. Every call of `XipSignClient` passes its failure through here.
    ///
    /// The answer stays with a refusal of the API's alone. Any other answer, whatever its status,
    /// goes with its status and "The answer couldn't be read.", and none of its bytes, its headers
    /// or its cause, which may hold an address or a key. The system's own error holds more than its
    /// caller needs, which may lead back to the request and so to the key, so it goes on as a
    /// `URLError` of its code and the address it failed at, and nothing else. A call cancelled before
    /// it was sent got no answer, and its `CancellationError`, which holds nothing, goes on as it is.
    func failing(_ failure: ErrorResponse) -> ErrorResponse {
        if failure.refusal != nil {
            return failure
        }
        switch failure {
        case let .error(status, _, _, cause):
            if cause is CancellationError {
                return .error(status, nil, nil, cause)
            }
            let system = cause as NSError
            if system.domain == NSURLErrorDomain {
                // Linux makes no code of a number it has no name for, where Apple takes any.
                let code: URLError.Code? = URLError.Code(rawValue: system.code)
                return .error(status, nil, nil, URLError(code ?? .unknown, userInfo: addressOnly(of: system)))
            }
            return .error(status, nil, nil, XipSignError.unreadableAnswer)
        }
    }
}

struct XipSignRequestBuilderFactory: RequestBuilderFactory {
    func getNonDecodableBuilder<T>() -> RequestBuilder<T>.Type {
        XipSignPlainRequestBuilder<T>.self
    }

    func getBuilder<T: Decodable>() -> RequestBuilder<T>.Type {
        XipSignRequestBuilder<T>.self
    }
}

/// The settings a builder was made with. These builders are made only by a XipSignConfiguration's
/// factory, so a builder with other settings is a fault in the SDK itself.
private func own(_ configuration: XipSignSDKAPIConfiguration) -> XipSignConfiguration {
    guard let own = configuration as? XipSignConfiguration else {
        preconditionFailure()
    }
    return own
}

/// A call's seconds, held over the whole call. Linux's Foundation times out only a wait between two
/// pieces of data, so an answer that keeps coming would hold a call there past its seconds. The SDK
/// makes no call again, so a call is one request, and its seconds run from its sending until its
/// answer has come. Where they run out first, the request is cancelled and the call fails as one that
/// timed out, with `URLError.timedOut`; a call its caller cancels fails as cancelled.
final class Deadline: @unchecked Sendable {
    private let lock = NSLock()
    private let task: RequestTask
    private let seconds: TimeInterval
    private var timer: DispatchSourceTimer?
    /// Whether the seconds ran out while the request was still running.
    private var reached = false
    /// Whether the call has ended.
    private var over = false

    init<T>(of builder: RequestBuilder<T>) {
        task = builder.requestTask
        seconds = own(builder.apiConfiguration).timeout
    }

    /// Starts the clock, once the request is sent.
    func start() {
        lock.withLock {
            guard !over else {
                return
            }
            let timer = DispatchSource.makeTimerSource(queue: .global())
            timer.schedule(deadline: .now() + seconds)
            timer.setEventHandler { [weak self] in
                self?.reach()
            }
            timer.resume()
            self.timer = timer
        }
    }

    /// Cancels the request where it is still running and its caller hasn't cancelled it, which
    /// leaves the task with none.
    private func reach() {
        let running = lock.withLock { () -> Bool in
            reached = !over && task.get() != nil
            return reached
        }
        if running {
            task.cancel()
        }
    }

    /// The call's result: a cancel its seconds running out made is a timeout.
    func ended<T>(_ result: Swift.Result<Response<T>, ErrorResponse>) -> Swift.Result<Response<T>, ErrorResponse> {
        let cutOff = lock.withLock { () -> Bool in
            over = true
            timer?.cancel()
            return reached
        }
        guard cutOff, case let .failure(.error(status, _, _, cause)) = result else {
            return result
        }
        let system = cause as NSError
        guard system.domain == NSURLErrorDomain, system.code == NSURLErrorCancelled else {
            return result
        }
        return .failure(.error(status, nil, nil, URLError(.timedOut, userInfo: addressOnly(of: system))))
    }
}

/// What the system's error may carry on: the address it failed at, and nothing else.
private func addressOnly(of system: NSError) -> [String: Any] {
    guard let address = system.userInfo[NSURLErrorFailingURLErrorKey] as? URL else {
        return [:]
    }
    return [NSURLErrorFailingURLErrorKey: address]
}

/// A request whose answer is read as a model.
final class XipSignRequestBuilder<T: Decodable>: URLSessionDecodableRequestBuilder<T>, @unchecked Sendable {
    override func createURLSession() -> URLSessionProtocol {
        own(apiConfiguration).session
    }

    @discardableResult
    override func execute(
        completion: @Sendable @escaping (_ result: Swift.Result<Response<T>, ErrorResponse>) -> Void
    ) -> RequestTask {
        let deadline = Deadline(of: self)
        defer { deadline.start() }
        return super.execute { completion(deadline.ended($0)) }
    }
}

/// A request whose answer is no model, as removing a webhook: the API answers it 204 with no body.
final class XipSignPlainRequestBuilder<T>: URLSessionRequestBuilder<T>, @unchecked Sendable {
    override func createURLSession() -> URLSessionProtocol {
        own(apiConfiguration).session
    }

    @discardableResult
    override func execute(
        completion: @Sendable @escaping (_ result: Swift.Result<Response<T>, ErrorResponse>) -> Void
    ) -> RequestTask {
        let deadline = Deadline(of: self)
        defer { deadline.start() }
        return super.execute { completion(only204(deadline.ended($0))) }
    }
}

/// The result of a call with no body to read, which only the API's 204 is a success of: any other
/// success, such as a gateway's page, isn't its answer.
private func only204<T>(
    _ result: Swift.Result<Response<T>, ErrorResponse>
) -> Swift.Result<Response<T>, ErrorResponse> {
    guard case let .success(response) = result, response.statusCode != 204 else {
        return result
    }
    return .failure(.error(response.statusCode, nil, nil, XipSignError.unreadableAnswer))
}
