import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// What a spec has the stand-in answer: a status, headers and a body, or no answer at all.
struct StandInAnswer: Sendable {
    var status: Int
    var headers: [String: String]
    var body: Data
    /// Where set, the stand-in answers with this failure in place of a response.
    var failure: URLError.Code?
    /// The seconds the stand-in sends a space every tenth of a second before the body, as a server
    /// that keeps sending; none where it sends the body at once.
    var sendingSeconds: TimeInterval = 0

    static func json(_ status: Int, _ body: String) -> StandInAnswer {
        of(status, Data(body.utf8), ["Content-Type": "application/json"])
    }

    /// An answer whose body comes after a space every tenth of a second for `seconds`.
    static func keepsSending(for seconds: TimeInterval, _ body: String) -> StandInAnswer {
        var answer = json(200, body)
        answer.sendingSeconds = seconds
        return answer
    }

    static func of(_ status: Int, _ body: Data, _ headers: [String: String] = [:]) -> StandInAnswer {
        StandInAnswer(status: status, headers: headers, body: body, failure: nil)
    }

    static func failing(_ code: URLError.Code) -> StandInAnswer {
        StandInAnswer(status: 0, headers: [:], body: Data(), failure: code)
    }
}

/// A request as the stand-in saw it.
struct StandInRequest: Sendable {
    var url: URL
    var method: String
    var headers: [String: String]
    var body: Data

    func header(_ name: String) -> String? {
        headers.first { $0.key.lowercased() == name.lowercased() }?.value
    }
}

/// The network, for the specs: the protocol class a client's session sends through in place of it.
/// It records each request it is given, and answers as the spec has it answer. The specs that use it
/// run one at a time, so that what it records is one spec's.
final class StandIn: URLProtocol, @unchecked Sendable {
    private final class Book: @unchecked Sendable {
        private let lock = NSLock()
        private var requests: [StandInRequest] = []
        private var answering: @Sendable (StandInRequest) -> StandInAnswer = { _ in .json(200, "{}") }

        func reset(_ next: @escaping @Sendable (StandInRequest) -> StandInAnswer) {
            lock.withLock {
                requests = []
                answering = next
            }
        }

        func answer(_ request: StandInRequest) -> StandInAnswer {
            lock.withLock {
                requests.append(request)
                return answering(request)
            }
        }

        var seen: [StandInRequest] {
            lock.withLock { requests }
        }
    }

    private static let book = Book()

    /// Starts a spec: forgets what was seen, and answers each request as `answering` says.
    static func begin(answering: @escaping @Sendable (StandInRequest) -> StandInAnswer) {
        book.reset(answering)
    }

    /// Starts a spec in which every request gets the same answer.
    static func begin(_ answer: StandInAnswer) {
        book.reset { _ in answer }
    }

    /// Each request seen since the spec began, in the order they came.
    static var seen: [StandInRequest] { book.seen }

    /// Whether the session has stopped this load, after which nothing more goes to its client: on
    /// Linux, a client called once its task has ended stops the app.
    private var stopped = false
    private let sending = NSLock()

    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }
        let answer = Self.book.answer(StandInRequest(
            url: url,
            method: request.httpMethod ?? "GET",
            headers: request.allHTTPHeaderFields ?? [:],
            body: sentBody()
        ))
        if let failure = answer.failure {
            client?.urlProtocol(self, didFailWithError: URLError(failure))
            return
        }
        guard let response = HTTPURLResponse(
            url: url, statusCode: answer.status, httpVersion: "HTTP/1.1", headerFields: answer.headers
        ) else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        if answer.sendingSeconds > 0 {
            send(answer.body, until: .now() + answer.sendingSeconds)
            return
        }
        client?.urlProtocol(self, didLoad: answer.body)
        client?.urlProtocolDidFinishLoading(self)
    }

    /// The stand-in as the queue that sends for it holds it: on Linux, URLProtocol isn't Sendable,
    /// whatever a subclass declares.
    private struct Loading: @unchecked Sendable {
        let standIn: StandIn
    }

    /// Sends a space every tenth of a second until `end`, then the body, and stops where the session
    /// stops the load. A URLProtocol's client may be called from any thread: it is Sendable.
    private func send(_ body: Data, until end: DispatchTime) {
        let loading = Loading(standIn: self)
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.1) {
            loading.standIn.sendNext(body, until: end)
        }
    }

    /// Sends what is due now, and asks to be called again where there is more to send.
    private func sendNext(_ body: Data, until end: DispatchTime) {
        let more = sending.withLock { () -> Bool in
            if stopped {
                return false
            }
            if DispatchTime.now() < end {
                client?.urlProtocol(self, didLoad: Data(" ".utf8))
                return true
            }
            client?.urlProtocol(self, didLoad: body)
            client?.urlProtocolDidFinishLoading(self)
            stopped = true
            return false
        }
        if more {
            send(body, until: end)
        }
    }

    /// Ends any sending, so that nothing reaches the client after this.
    override func stopLoading() {
        sending.withLock { stopped = true }
    }

    /// A session hands a protocol a request's body as a stream.
    private func sentBody() -> Data {
        if let body = request.httpBody {
            return body
        }
        guard let stream = request.httpBodyStream else {
            return Data()
        }
        stream.open()
        defer { stream.close() }
        var body = Data()
        var buffer = [UInt8](repeating: 0, count: 4096)
        while stream.hasBytesAvailable {
            let count = stream.read(&buffer, maxLength: buffer.count)
            if count <= 0 {
                break
            }
            body.append(buffer, count: count)
        }
        return body
    }
}
