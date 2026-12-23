import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing

@testable import XipSignSDK

extension Specs {
    @Test(
        "A client isn't made with no key, or with one a header can't carry",
        arguments: ["", " ", "a key", "key\n", "clé"]
    )
    func noKeyNoClient(key: String) {
        do throws(XipSignError) {
            _ = try XipSignClient(apiKey: key)
            Issue.record("A client was made from \(key.debugDescription).")
        } catch {
            #expect(error == .noAPIKey)
        }
    }

    @Test(
        "A client calls https, or this machine, and no other address",
        arguments: [
            "http://api.xipsign.com", "http://example.com", "http://127.example.com", "http://127.1", "ftp://x",
            "api.xipsign.com", "https://",
        ]
    )
    func onlyHTTPSLeavesThisMachine(address: String) throws {
        let url = try #require(URL(string: address))
        do throws(XipSignError) {
            _ = try XipSignClient(apiKey: Answers.key, baseURL: url)
            Issue.record("A client was made for \(address).")
        } catch {
            #expect(error == .notHTTPS)
        }
    }

    @Test(
        "A client takes https anywhere, and http on this machine, one slash at the end gone",
        arguments: [
            ("https://sign.example.com/", "https://sign.example.com"),
            ("http://localhost:8080", "http://localhost:8080"),
            ("http://127.0.0.1:8080/api/", "http://127.0.0.1:8080/api"),
            ("http://[::1]:8080", "http://[::1]:8080"),
        ]
    )
    func theBaseURLIsTaken(given: String, kept: String) throws {
        let url = try #require(URL(string: given))
        #expect(try XipSignClient.address(url, environment: { _ in nil }) == kept)
    }

    @Test(
        "A client isn't made for http on this machine while a proxy is set for http",
        arguments: ["http_proxy", "all_proxy", "ALL_PROXY"]
    )
    func aProxyForHTTPKeepsAClientOffHTTP(variable: String) throws {
        let local = try #require(URL(string: "http://localhost:8080"))
        do {
            _ = try Specs.client(baseURL: local, environment: { $0 == variable ? Answers.proxy : nil })
            Issue.record("A client was made for http with \(variable) set.")
        } catch {
            #expect(error as? XipSignError == .notHTTPS)
        }
    }

    @Test(
        "A call to http on this machine fails, unsent, where a proxy has been set for http since",
        arguments: ["http_proxy", "all_proxy", "ALL_PROXY"]
    )
    func aProxySetSinceKeepsACallOffHTTP(variable: String) async throws {
        StandIn.begin(.json(404, Answers.refusal("not_found")))
        let environment = ChangingEnvironment()
        let client = try Specs.client(
            baseURL: URL(string: "http://localhost:8080"), environment: { environment.read($0) }
        )
        environment.set(variable, Answers.proxy)
        let failure = await Specs.failure { try await client.getEnvelope(id: Answers.id) }
        guard case let .error(_, data, response, cause)? = failure else {
            Issue.record("The call went through.")
            return
        }
        #expect(cause as? XipSignError == .notHTTPS)
        #expect(data == nil && response == nil)
        #expect(StandIn.seen.isEmpty)
    }

    @Test(
        "A client calls https while a proxy is set for http",
        arguments: ["http_proxy", "all_proxy", "ALL_PROXY"]
    )
    func aProxyForHTTPLeavesHTTPSAsItIs(variable: String) async throws {
        StandIn.begin(.json(404, Answers.refusal("not_found")))
        let client = try Specs.client(environment: { $0 == variable ? Answers.proxy : nil })
        let failure = await Specs.failure { try await client.getEnvelope(id: Answers.id) }
        #expect(failure?.refusal?.code == "not_found")
        #expect(StandIn.seen.count == 1)
    }

    // libcurl takes no proxy for http from a variable that is empty, from HTTP_PROXY, or from a
    // variable for https.
    @Test(
        "A client calls http on this machine while no proxy is set for http",
        arguments: [
            [:],
            ["http_proxy": ""],
            ["all_proxy": "", "ALL_PROXY": ""],
            ["HTTP_PROXY": Answers.proxy, "https_proxy": Answers.proxy, "HTTPS_PROXY": Answers.proxy, "no_proxy": "*"],
        ] as [[String: String]]
    )
    func noProxyForHTTPLetsAClientCallThisMachine(environment: [String: String]) async throws {
        StandIn.begin(.json(404, Answers.refusal("not_found")))
        let client = try Specs.client(baseURL: URL(string: "http://localhost:8080"), environment: { environment[$0] })
        let failure = await Specs.failure { try await client.getEnvelope(id: Answers.id) }
        #expect(failure?.refusal?.code == "not_found")
        #expect(StandIn.seen.map(\.url.absoluteString) == ["http://localhost:8080/envelopes/" + Answers.id])
        #expect(StandIn.seen.first?.header("Authorization") == "Bearer " + Answers.key)
    }

    // Apple's Foundation takes an empty dictionary as no proxy, in place of the system's settings;
    // Linux's keeps it and reads it nowhere.
    @Test func aClientOnHTTPGoesThroughNoProxyOfTheSystemsAndOneOnHTTPSAsTheSystemHasIt() throws {
        let local = try Specs.client(baseURL: URL(string: "http://localhost:8080"))
        let remote = try Specs.client()
        let given = local.configuration.session.configuration.connectionProxyDictionary
        let kept = remote.configuration.session.configuration.connectionProxyDictionary
        #expect(given?.isEmpty == true)
        #expect(kept?.count == URLSessionConfiguration.ephemeral.connectionProxyDictionary?.count)
    }

    @Test(
        "A timeout is whole seconds, rounded up, from one to the longest, which one not finite takes",
        arguments: [
            (1, 1),
            (90.5, 91),
            (0.5, 1),
            (0, 1),
            (-1, 1),
            (XipSignClient.longestTimeoutSeconds, XipSignClient.longestTimeoutSeconds),
            (XipSignClient.longestTimeoutSeconds + 1, XipSignClient.longestTimeoutSeconds),
            (1e300, XipSignClient.longestTimeoutSeconds),
            (TimeInterval.infinity, XipSignClient.longestTimeoutSeconds),
            (-TimeInterval.infinity, XipSignClient.longestTimeoutSeconds),
            (TimeInterval.nan, XipSignClient.longestTimeoutSeconds),
        ] as [(TimeInterval, TimeInterval)]
    )
    func aCallsTimeoutIsHeldToWholeSeconds(given: TimeInterval, taken: TimeInterval) throws {
        let session = try XipSignClient(apiKey: Answers.key, timeout: given).configuration.session.configuration
        #expect(session.timeoutIntervalForRequest == taken)
        #expect(session.timeoutIntervalForResource == taken)
    }

    @Test func aCallMayTakeTheDefaultSecondsUnlessTheClientIsGivenItsOwn() throws {
        // Longer than the 115 the API may take over a file it turns into a PDF.
        #expect(XipSignClient.timeoutSeconds == 120)
        let session = try XipSignClient(apiKey: Answers.key).configuration.session.configuration
        #expect(session.timeoutIntervalForRequest == XipSignClient.timeoutSeconds)
        #expect(session.timeoutIntervalForResource == XipSignClient.timeoutSeconds)
    }

    @Test func eachClientKeepsItsKeyToItself() async throws {
        StandIn.begin(.json(404, Answers.refusal("not_found")))
        let first = try Specs.client()
        let second = try Specs.client(key: Answers.otherKey)
        _ = await Specs.failure { try await first.getEnvelope(id: Answers.id) }
        _ = await Specs.failure { try await second.getEnvelope(id: Answers.id) }
        _ = await Specs.failure { try await first.getEnvelope(id: Answers.id) }
        #expect(StandIn.seen.map { $0.header("Authorization") } == [
            "Bearer " + Answers.key,
            "Bearer " + Answers.otherKey,
            "Bearer " + Answers.key,
        ])
    }

    @Test func theKeyOrTheTokenGoesToTheClientsAddressAndToNoOther() throws {
        let addresses = [
            "\(ApiVersion.origin)/envelopes/\(Answers.id)",
            "\(ApiVersion.origin).example.com/envelopes/\(Answers.id)",
            "\(ApiVersion.origin)@example.com/envelopes/\(Answers.id)",
            "https://example.com/envelopes/\(Answers.id)",
            "http://api.xipsign.com/envelopes/\(Answers.id)",
        ]
        for credential in [Answers.key, Answers.token] {
            let client = try Specs.client(key: credential)
            let signer = XipSignSigner(key: credential, base: ApiVersion.origin)
            let builder = XipSignAPI.getEnvelopeWithRequestBuilder(id: Answers.id, apiConfiguration: client.configuration)
            var authorizations: [String?] = []
            for address in addresses {
                signer.intercept(
                    urlRequest: URLRequest(url: try #require(URL(string: address))),
                    urlSession: client.configuration.session,
                    requestBuilder: builder
                ) { result in
                    if case let .success(request) = result {
                        authorizations.append(request.value(forHTTPHeaderField: "Authorization"))
                    }
                }
            }
            #expect(authorizations == ["Bearer " + credential, nil, nil, nil, nil])
        }
    }

    // Asked through the delegate's protocol, as a session asks: a method the protocol doesn't take
    // leaves the session its default, which follows. A stand-in for the network can't offer a
    // redirect on Linux.
    @Test func noRedirectIsFollowed() async throws {
        let client = try Specs.client()
        let session = client.configuration.session
        let delegate: any URLSessionTaskDelegate = try #require(session.delegate as? NoRedirects)
        let from = try #require(URL(string: ApiVersion.origin + "/envelopes/" + Answers.id))
        let elsewhere = try #require(URL(string: "https://example.com/elsewhere"))
        let response = try #require(
            HTTPURLResponse(url: from, statusCode: 302, httpVersion: "HTTP/1.1", headerFields: [:])
        )
        let task = session.dataTask(with: from)
        let next = URLRequest(url: elsewhere)
        let followed: URLRequest? = await withCheckedContinuation { answered in
            let answer: @Sendable (URLRequest?) -> Void = { answered.resume(returning: $0) }
            #if canImport(FoundationNetworking)
            delegate.urlSession(
                session, task: task, willPerformHTTPRedirection: response, newRequest: next,
                completionHandler: answer
            )
            #else
            // Here the method is optional: a delegate without it is never asked, and so follows.
            let asked: Void? = delegate.urlSession?(
                session, task: task, willPerformHTTPRedirection: response, newRequest: next,
                completionHandler: answer
            )
            if asked == nil {
                answer(next)
            }
            #endif
        }
        #expect(followed == nil)
    }

    @Test func aCallIsNeverMadeAgainForYou() async throws {
        StandIn.begin(.json(503, Answers.refusal("service_unavailable")))
        let client = try Specs.client()
        let failure = await Specs.failure { try await client.getEnvelope(id: Answers.id) }
        #expect(failure != nil)
        #expect(StandIn.seen.count == 1)
    }

    @Test(
        "A refusal keeps its headers, its Retry-After among them",
        arguments: [(429, "rate_limit_exceeded"), (503, "service_unavailable")] as [(Int, String)]
    )
    func aRefusalKeepsItsRetryAfter(status: Int, code: String) async throws {
        StandIn.begin(.of(
            status, Data(Answers.refusal(code).utf8), ["Content-Type": "application/json", "Retry-After": "30"]
        ))
        let client = try Specs.client()
        let failure = await Specs.failure { try await client.getEnvelope(id: Answers.id) }
        guard case let .error(seen, _, response, _)? = failure else {
            Issue.record("The call went through.")
            return
        }
        #expect(seen == status)
        #expect(failure?.refusal?.code == code)
        #expect((response as? HTTPURLResponse)?.value(forHTTPHeaderField: "Retry-After") == "30")
    }

    @Test func aCallIsCutOffAtItsSecondsWhileItsAnswerKeepsComing() async throws {
        StandIn.begin(.keepsSending(for: 10, "{}"))
        let client = try Specs.client(timeout: 1)
        let started = DispatchTime.now()
        let failure = await Specs.failure { try await client.getEnvelope(id: Answers.id) }
        let seconds = Double(DispatchTime.now().uptimeNanoseconds - started.uptimeNanoseconds) / 1_000_000_000
        guard case let .error(_, data, response, cause)? = failure else {
            Issue.record("The call went through.")
            return
        }
        let timedOut = try #require(cause as? URLError)
        #expect(timedOut.code == .timedOut)
        #expect(timedOut.failingURL?.absoluteString == ApiVersion.origin + "/envelopes/" + Answers.id)
        #expect(data == nil && response == nil)
        #expect(seconds >= 0.9 && seconds < 5, "\(seconds)")
    }

    @Test func aCallYouCancelFailsAsCancelledAndNotAsTimedOut() async throws {
        StandIn.begin(.keepsSending(for: 10, "{}"))
        let client = try Specs.client(timeout: 5)
        let call = Task { await Specs.failure { try await client.getEnvelope(id: Answers.id) } }
        var waits = 0
        while StandIn.seen.isEmpty && waits < 500 {
            try await Task.sleep(nanoseconds: 10_000_000)
            waits += 1
        }
        call.cancel()
        let failure = await call.value
        guard case let .error(_, _, _, cause)? = failure else {
            Issue.record("The call went through.")
            return
        }
        #expect(!StandIn.seen.isEmpty)
        #expect((cause as? URLError)?.code == .cancelled)
    }

    @Test func aRefusalIsTheAPIsOwnAnswer() async throws {
        StandIn.begin(.json(401, Answers.refusal("invalid_api_key")))
        let client = try Specs.client()
        let read = await Specs.failure { try await client.getEnvelope(id: Answers.id) }
        let listed = await Specs.failure { try await client.listEnvelopes() }
        let voided = await Specs.failure { try await client.voidEnvelope(id: Answers.id, idempotencyKey: Answers.once) }
        for failure in [read, listed, voided] {
            #expect(failure?.refusal?.code == "invalid_api_key")
            #expect(failure?.refusal?.requestId == "req_spec")
        }
    }

    @Test func aDroppedConnectionCarriesItsCodeAndAddressAndNothingThatLeadsToTheKey() async throws {
        StandIn.begin(.failing(.networkConnectionLost))
        let client = try Specs.client()
        let failure = await Specs.failure { try await client.getEnvelope(id: Answers.id) }
        let cause: URLError? = if case let .error(_, data, response, cause)? = failure {
            data == nil && response == nil ? cause as? URLError : nil
        } else {
            nil
        }
        let dropped = try #require(cause)
        #expect(failure?.refusal == nil)
        #expect(dropped.code == .networkConnectionLost)
        let carried = Set((dropped as NSError).userInfo.keys)
        #expect(carried.isSubset(of: [NSURLErrorFailingURLErrorKey]))
        #expect(!Specs.dumped(failure as Any).contains(Answers.key))
        #expect(!String(reflecting: dropped as NSError).contains(Answers.key))
        // The stand-in was sent the key, so there was one to leave behind.
        #expect(StandIn.seen.first?.header("Authorization") == "Bearer " + Answers.key)
    }

    // A connected app's access token is the client's one credential, as a key is: it goes to the API as
    // a bearer token, and neither a failed call nor a printed client holds it.
    @Test func aConnectedAppsTokenIsSentAsAKeyIsAndIsLeftBehindAsAKeyIs() async throws {
        StandIn.begin(.failing(.networkConnectionLost))
        let client = try Specs.client(key: Answers.token)
        let failure = await Specs.failure { try await client.getConnection() }
        #expect(StandIn.seen.map { $0.header("Authorization") } == ["Bearer " + Answers.token])
        #expect(failure != nil)
        #expect(!Specs.dumped(failure as Any).contains(Answers.token))
        #expect(!Specs.dumped(client).contains(Answers.token))
        #expect(!String(reflecting: client).contains(Answers.token))
    }

    @Test func whatTheSystemsErrorCarriesStaysBehind() throws {
        // This one holds, beside its address, something that would give the key away if it came along.
        let address = try #require(URL(string: ApiVersion.origin + "/envelopes/" + Answers.id))
        let system = URLError(.networkConnectionLost, userInfo: [
            NSURLErrorFailingURLErrorKey: address,
            "_NSURLErrorFailingURLSessionTaskErrorKey": "Bearer " + Answers.key,
        ])
        let failed = try Specs.client().configuration.failing(.error(-1, nil, nil, system))
        switch failed {
        case let .error(_, _, _, cause):
            let kept = try #require(cause as? URLError)
            #expect(kept.code == .networkConnectionLost)
            #expect(kept.failingURL == address)
            #expect(Set((kept as NSError).userInfo.keys) == [NSURLErrorFailingURLErrorKey])
            #expect(!Specs.dumped(cause).contains(Answers.key))
        }
    }

    @Test(
        "An answer that can't be read, an empty one too, fails with its status and nothing of it",
        arguments: [
            (200, ""),
            (200, "not JSON"),
            (200, #"{"url":"\#(Answers.address)"}"#),
            (502, "<p>\(Answers.address)</p>"),
            (403, #"{"error":"\#(Answers.address)"}"#),
        ]
    )
    func anAnswerThatCantBeReadFailsWithNoneOfIt(status: Int, body: String) async throws {
        StandIn.begin(.json(status, body))
        let client = try Specs.client()
        let failure = await Specs.failure { try await client.getEnvelope(id: Answers.id) }
        var kept = true
        var cause: Error?
        if case let .error(seen, data, response, why)? = failure {
            kept = seen != status || data != nil || response != nil
            cause = why
        }
        #expect(!kept)
        #expect(cause as? XipSignError == .unreadableAnswer)
        #expect(!Specs.dumped(failure as Any).contains(Answers.address))
    }

    @Test func aCallCancelledBeforeItsSentSaysSo() async throws {
        StandIn.begin(.json(200, "{}"))
        let client = try Specs.client()
        let call = Task { () -> ErrorResponse? in
            withUnsafeCurrentTask { $0?.cancel() }
            return await Specs.failure { try await client.getEnvelope(id: Answers.id) }
        }
        let failure = await call.value
        guard case let .error(_, data, response, cause)? = failure else {
            Issue.record("The call went through.")
            return
        }
        #expect(cause is CancellationError)
        #expect(data == nil && response == nil)
        #expect(StandIn.seen.isEmpty)
    }

    @Test func aCallWhoseContentTypeNothingEncodesFailsAndSendsNothing() async throws {
        StandIn.begin(.json(200, "{}"))
        let configuration = XipSignConfiguration(
            base: "https://sign.example.com", key: Answers.key, timeout: 5, standIn: [StandIn.self]
        )
        configuration.customHeaders = ["Content-Type": "text/plain"]
        let failure = await Specs.failure {
            try await XipSignAPI.voidEnvelope(
                id: Answers.id, idempotencyKey: Answers.once, apiConfiguration: configuration
            )
        }
        guard case let .error(status, data, response, cause)? = failure else {
            Issue.record("The call went through.")
            return
        }
        #expect(cause as? XipSignError == .notJSON)
        #expect(status == 415)
        #expect(data == nil && response == nil)
        #expect(StandIn.seen.isEmpty)
    }
}

/// An environment a spec changes once a client is made.
private final class ChangingEnvironment: @unchecked Sendable {
    private let lock = NSLock()
    private var values: [String: String] = [:]

    func set(_ name: String, _ value: String) {
        lock.withLock { values[name] = value }
    }

    func read(_ name: String) -> String? {
        lock.withLock { values[name] }
    }
}
