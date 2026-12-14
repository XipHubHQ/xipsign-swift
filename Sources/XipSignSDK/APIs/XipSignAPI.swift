import Foundation

open class XipSignAPI {

    /**
     Convert a document to a PDF
     
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func convertDocument(convertDocument: ConvertDocument, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> ConvertedDocument {
        return try await convertDocumentWithRequestBuilder(convertDocument: convertDocument, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Convert a document to a PDF
     - POST /document-conversions
     - Turns a file into a PDF and answers it as an envelope's document, to send as documents[0] of the create request. The name's extension says the format, one of .doc .docx .docm .dot .dotx .dotm .rtf .txt .htm .html .wpd .xls .xlsx .xlsm .csv .ppt .pptx .pptm .pps .ppsx .pot .potx .jpg .jpeg .png .gif .bmp .tif .tiff, and the bytes must be of that kind. The file and the PDF are each at most 25 MiB, which the request and the answer hold as base64. The answer's name is the file's with .pdf in place of its extension. A request sent again converts again. The envelope's document is XipSign's copy of this PDF: place the fields by position on its pages.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func convertDocumentWithRequestBuilder(convertDocument: ConvertDocument, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<ConvertedDocument> {
        let localVariablePath = "/document-conversions"
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters = JSONEncodingHelper.encodingParameters(forEncodableObject: convertDocument, codableHelper: apiConfiguration.codableHelper)

        let localVariableUrlComponents = URLComponents(string: localVariableURLString)

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            "Content-Type": "application/json",
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<ConvertedDocument>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

        return localVariableRequestBuilder.init(method: "POST", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
    }

    /**
     Create a draft
     
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func createDraft(idempotencyKey: String, createDraft: CreateDraft, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> DraftCreated {
        return try await createDraftWithRequestBuilder(idempotencyKey: idempotencyKey, createDraft: createDraft, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Create a draft
     - POST /drafts
     - Reads each document from its url once and keeps it: an https link on a public host, answering 200 with a PDF of at most 25 MiB whose SHA-256 is sha256. XipSign keeps its own copy of the document, which the signer is shown and which is sealed: the envelope's documents give that copy's size_bytes and sha256. A document is at most 2000 pages. One XipSign does not take answers invalid_request, whose details give its place as document and a reason: unreadable, signed, too_many_pages. Send the person to prepare_url, which opens the draft in the web app for sender_email, signed in and a member of the key's org: the first time before expires_at, and for that person alone after. The envelope they send has the draft's id and the key's mode, so getEnvelope and getSealedCopy read it and the org's webhooks of that mode are told of it. An org's drafts are limited: past the limit the answer is rate_limit_exceeded, with Retry-After. A request sent again within 24 hours with the same Idempotency-Key and body is answered with the first response and its X-Request-Id, prepare_url null.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func createDraftWithRequestBuilder(idempotencyKey: String, createDraft: CreateDraft, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<DraftCreated> {
        let localVariablePath = "/drafts"
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters = JSONEncodingHelper.encodingParameters(forEncodableObject: createDraft, codableHelper: apiConfiguration.codableHelper)

        let localVariableUrlComponents = URLComponents(string: localVariableURLString)

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            "Content-Type": "application/json",
            "Idempotency-Key": idempotencyKey.asParameter(codableHelper: apiConfiguration.codableHelper),
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<DraftCreated>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

        return localVariableRequestBuilder.init(method: "POST", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
    }

    /**
     Create an envelope
     
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func createEnvelope(idempotencyKey: String, createEnvelope: CreateEnvelope, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> EnvelopeCreated {
        return try await createEnvelopeWithRequestBuilder(idempotencyKey: idempotencyKey, createEnvelope: createEnvelope, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Create an envelope
     - POST /envelopes
     - The document is at most 25 MiB, which the request holds as base64. XipSign keeps its own copy of the document, which the signer is shown and which is sealed: the envelope's documents give that copy's size_bytes and sha256. A document is at most 2000 pages. One XipSign does not take answers invalid_request, whose details give its place as document and a reason: unreadable, signed, too_many_pages. An org's envelopes are limited, and so are those to one recipient's address: past a limit the answer is rate_limit_exceeded, with Retry-After. A request sent again within 24 hours with the same Idempotency-Key and body is answered with the first response and its X-Request-Id.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func createEnvelopeWithRequestBuilder(idempotencyKey: String, createEnvelope: CreateEnvelope, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<EnvelopeCreated> {
        let localVariablePath = "/envelopes"
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters = JSONEncodingHelper.encodingParameters(forEncodableObject: createEnvelope, codableHelper: apiConfiguration.codableHelper)

        let localVariableUrlComponents = URLComponents(string: localVariableURLString)

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            "Content-Type": "application/json",
            "Idempotency-Key": idempotencyKey.asParameter(codableHelper: apiConfiguration.codableHelper),
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<EnvelopeCreated>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

        return localVariableRequestBuilder.init(method: "POST", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
    }

    /**
     Create an envelope from a template
     
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func createEnvelopeFromTemplate(id: String, idempotencyKey: String, createEnvelopeFromTemplate: CreateEnvelopeFromTemplate, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> EnvelopeCreated {
        return try await createEnvelopeFromTemplateWithRequestBuilder(id: id, idempotencyKey: idempotencyKey, createEnvelopeFromTemplate: createEnvelopeFromTemplate, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Create an envelope from a template
     - POST /templates/{id}/envelopes
     - Creates an envelope from a template of the key's org, with the template's document, fields and signing order. recipients holds one person for each of the template's roles, in the template's order, and each signs or gets a copy as the role in their place does. Any other template answers not_found. An org's envelopes are limited, and so are those to one recipient's address: past a limit the answer is rate_limit_exceeded, with Retry-After. A request sent again within 24 hours with the same Idempotency-Key and body is answered with the first response and its X-Request-Id.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func createEnvelopeFromTemplateWithRequestBuilder(id: String, idempotencyKey: String, createEnvelopeFromTemplate: CreateEnvelopeFromTemplate, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<EnvelopeCreated> {
        var localVariablePath = "/templates/{id}/envelopes"
        let idPreEscape = "\(APIHelper.mapValueToPathItem(id))"
        let idPostEscape = idPreEscape.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(CharacterSet(charactersIn: "/"))) ?? ""
        localVariablePath = localVariablePath.replacingOccurrences(of: "{id}", with: idPostEscape, options: .literal, range: nil)
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters = JSONEncodingHelper.encodingParameters(forEncodableObject: createEnvelopeFromTemplate, codableHelper: apiConfiguration.codableHelper)

        let localVariableUrlComponents = URLComponents(string: localVariableURLString)

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            "Content-Type": "application/json",
            "Idempotency-Key": idempotencyKey.asParameter(codableHelper: apiConfiguration.codableHelper),
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<EnvelopeCreated>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

        return localVariableRequestBuilder.init(method: "POST", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
    }

    /**
     Create a signing session
     
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func createSigningSession(id: String, idempotencyKey: String, createSigningSession: CreateSigningSession, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> SigningSession {
        return try await createSigningSessionWithRequestBuilder(id: id, idempotencyKey: idempotencyKey, createSigningSession: createSigningSession, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Create a signing session
     - POST /envelopes/{id}/signing-sessions
     - Makes a session for a signer whose turn has come, in an envelope that is open, and answers with the embed_url to frame at origin: it opens once, until expires_at. At most 50 sessions are made for a signer in an envelope; past that, 409 conflict. A request sent again within 24 hours with the same Idempotency-Key and body is answered with the first response and its X-Request-Id, embed_url null. At each end it shows, the frame posts {"type":"xipsign.signing.ended","session_id","envelope_id","outcome"} to window.parent, targeted at origin, with outcome one of signed, declined, expired, closed, not_your_turn, code_locked, gone, envelope_id null on gone. Check the message's origin and its source frame, and take the signed webhook as the outcome: the message carries no proof.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func createSigningSessionWithRequestBuilder(id: String, idempotencyKey: String, createSigningSession: CreateSigningSession, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<SigningSession> {
        var localVariablePath = "/envelopes/{id}/signing-sessions"
        let idPreEscape = "\(APIHelper.mapValueToPathItem(id))"
        let idPostEscape = idPreEscape.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(CharacterSet(charactersIn: "/"))) ?? ""
        localVariablePath = localVariablePath.replacingOccurrences(of: "{id}", with: idPostEscape, options: .literal, range: nil)
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters = JSONEncodingHelper.encodingParameters(forEncodableObject: createSigningSession, codableHelper: apiConfiguration.codableHelper)

        let localVariableUrlComponents = URLComponents(string: localVariableURLString)

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            "Content-Type": "application/json",
            "Idempotency-Key": idempotencyKey.asParameter(codableHelper: apiConfiguration.codableHelper),
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<SigningSession>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

        return localVariableRequestBuilder.init(method: "POST", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
    }

    /**
     Retrieve an envelope
     
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func getEnvelope(id: String, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> Envelope {
        return try await getEnvelopeWithRequestBuilder(id: id, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Retrieve an envelope
     - GET /envelopes/{id}
     - Reads an envelope of the key's org and environment. Any other envelope answers not_found. An envelope every signer has signed is signed until its seal is made, and completed after. While it is signed, seal_failure holds the code and the time of the last try that did not finish, and is null before one fails and once it is completed; XipSign tries again. The codes: credential_unconfigured, no signing key is set for the environment of the envelope; signer_unavailable, the signing key did not answer; signer_certificate_invalid, the signing certificate cannot be used; timestamp_missing, no timestamp was given; timestamp_invalid, a timestamp given did not verify; signature_invalid, the signature did not verify; signature_too_large, the signature did not fit in the file; document_altered, the sealed file did not begin with the file sealed; document_unreadable, the document is not a readable PDF; document_missing, the stored document is missing or is not the one recorded; storage_unavailable, the document store did not answer; ledger_unverified, the envelope's record did not verify; fields_mismatch, a field's value is not the one the record holds; final_document_invalid, the final document cannot be drawn. Once it is completed, sealed_copy holds the size, the SHA-256 and the time of its sealed copy, and is null before.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func getEnvelopeWithRequestBuilder(id: String, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<Envelope> {
        var localVariablePath = "/envelopes/{id}"
        let idPreEscape = "\(APIHelper.mapValueToPathItem(id))"
        let idPostEscape = idPreEscape.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(CharacterSet(charactersIn: "/"))) ?? ""
        localVariablePath = localVariablePath.replacingOccurrences(of: "{id}", with: idPostEscape, options: .literal, range: nil)
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters: [String: any Sendable]? = nil

        let localVariableUrlComponents = URLComponents(string: localVariableURLString)

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            :
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<Envelope>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

        return localVariableRequestBuilder.init(method: "GET", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
    }

    /**
     Retrieve an envelope's sealed copy
     
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func getSealedCopy(id: String, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> SealedCopyDownload {
        return try await getSealedCopyWithRequestBuilder(id: id, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Retrieve an envelope's sealed copy
     - GET /envelopes/{id}/sealed-copy
     - Answers a link to download the sealed copy of a completed envelope of the key's org and environment, with its size_bytes and sha256, which the downloaded file is checked against. The file is one PDF: the signed document with its certificate of completion as its last pages. The link is good until expires_at and stops at once if the key is revoked. An envelope that is not completed answers conflict, and any other answers not_found.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func getSealedCopyWithRequestBuilder(id: String, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<SealedCopyDownload> {
        var localVariablePath = "/envelopes/{id}/sealed-copy"
        let idPreEscape = "\(APIHelper.mapValueToPathItem(id))"
        let idPostEscape = idPreEscape.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(CharacterSet(charactersIn: "/"))) ?? ""
        localVariablePath = localVariablePath.replacingOccurrences(of: "{id}", with: idPostEscape, options: .literal, range: nil)
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters: [String: any Sendable]? = nil

        let localVariableUrlComponents = URLComponents(string: localVariableURLString)

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            :
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<SealedCopyDownload>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

        return localVariableRequestBuilder.init(method: "GET", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
    }

    public enum State_listEnvelopes: String, Sendable, CaseIterable {
        case waiting = "waiting"
        case completed = "completed"
        case declined = "declined"
        case expired = "expired"
        case canceled = "canceled"
    }

    /**
     List envelopes
     
     - parameter limit: (query)  (optional, default to 20)
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func listEnvelopes(state: State_listEnvelopes? = nil, startingAfter: String? = nil, endingBefore: String? = nil, limit: Int? = nil, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> EnvelopePage {
        return try await listEnvelopesWithRequestBuilder(state: state, startingAfter: startingAfter, endingBefore: endingBefore, limit: limit, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     List envelopes
     - GET /envelopes
     - Lists the envelopes of the key's org and environment. Newest first, 20 a page where limit is not sent. starting_after takes a page's next_cursor and ending_before its previous_cursor, with the same state and search.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter limit: (query)  (optional, default to 20)
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func listEnvelopesWithRequestBuilder(state: State_listEnvelopes? = nil, startingAfter: String? = nil, endingBefore: String? = nil, limit: Int? = nil, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<EnvelopePage> {
        let localVariablePath = "/envelopes"
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters: [String: any Sendable]? = nil

        var localVariableUrlComponents = URLComponents(string: localVariableURLString)
        localVariableUrlComponents?.queryItems = APIHelper.mapValuesToQueryItems([
            "state": (wrappedValue: state?.asParameter(codableHelper: apiConfiguration.codableHelper), isExplode: true),
            "starting_after": (wrappedValue: startingAfter?.asParameter(codableHelper: apiConfiguration.codableHelper), isExplode: true),
            "ending_before": (wrappedValue: endingBefore?.asParameter(codableHelper: apiConfiguration.codableHelper), isExplode: true),
            "limit": (wrappedValue: limit?.asParameter(codableHelper: apiConfiguration.codableHelper), isExplode: true),
        ])

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            :
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<EnvelopePage>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

        return localVariableRequestBuilder.init(method: "GET", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
    }

    /**
     Search envelopes
     
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func searchEnvelopes(searchEnvelopes: SearchEnvelopes, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> EnvelopePage {
        return try await searchEnvelopesWithRequestBuilder(searchEnvelopes: searchEnvelopes, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Search envelopes
     - POST /envelopes/search
     - Finds the envelopes of the key's org and environment whose title, or a recipient's name or email address, holds q, in any case. Newest first, 20 a page where limit is not sent. starting_after takes a page's next_cursor and ending_before its previous_cursor, with the same state and search.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func searchEnvelopesWithRequestBuilder(searchEnvelopes: SearchEnvelopes, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<EnvelopePage> {
        let localVariablePath = "/envelopes/search"
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters = JSONEncodingHelper.encodingParameters(forEncodableObject: searchEnvelopes, codableHelper: apiConfiguration.codableHelper)

        let localVariableUrlComponents = URLComponents(string: localVariableURLString)

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            "Content-Type": "application/json",
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<EnvelopePage>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

        return localVariableRequestBuilder.init(method: "POST", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
    }

    /**
     Void an envelope
     
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func voidEnvelope(id: String, idempotencyKey: String, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> EnvelopeVoided {
        return try await voidEnvelopeWithRequestBuilder(id: id, idempotencyKey: idempotencyKey, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Void an envelope
     - POST /envelopes/{id}/void
     - A request sent again within 24 hours with the same Idempotency-Key is answered with the first response and its X-Request-Id.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func voidEnvelopeWithRequestBuilder(id: String, idempotencyKey: String, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<EnvelopeVoided> {
        var localVariablePath = "/envelopes/{id}/void"
        let idPreEscape = "\(APIHelper.mapValueToPathItem(id))"
        let idPostEscape = idPreEscape.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(CharacterSet(charactersIn: "/"))) ?? ""
        localVariablePath = localVariablePath.replacingOccurrences(of: "{id}", with: idPostEscape, options: .literal, range: nil)
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters: [String: any Sendable]? = nil

        let localVariableUrlComponents = URLComponents(string: localVariableURLString)

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            "Idempotency-Key": idempotencyKey.asParameter(codableHelper: apiConfiguration.codableHelper),
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<EnvelopeVoided>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

        return localVariableRequestBuilder.init(method: "POST", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
    }
}
