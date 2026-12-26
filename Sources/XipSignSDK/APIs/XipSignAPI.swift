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
     - The document is at most 25 MiB, which the request holds as base64. XipSign keeps its own copy of the document, which the signer is shown and which is sealed: the envelope's documents give that copy's size_bytes and sha256. A document is at most 2000 pages. One XipSign does not take answers invalid_request, whose details give its place as document and a reason: unreadable, signed, too_many_pages. A field with shown_when shows only while the checkbox it names, by its place in fields from 1, is checked where checked is true, or is not checked where checked is false: the checkbox is another field of the same recipient and has no shown_when of its own. A field that is not showing needs no value and is not in the sealed copy. A value given to a field that the sender's own checkbox keeps from ever showing answers invalid_request. A field of kind attachment asks its signer for one file, a PDF, JPG or PNG of at most 100 pages, in the words of its label where it has one, and an envelope holds at most 5 of them. The pages of each attached file follow the documents' in the sealed copy, before its certificate of completion. An org's envelopes are limited, and so are those to one address, counted for each recipient whose mail reaches it, the recipient's own and the host's of a signer in person: past a limit the answer is rate_limit_exceeded, with Retry-After. A request sent again within 24 hours with the same Idempotency-Key and body is answered with the first response and its X-Request-Id.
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
     - Creates an envelope from a template of the key's org, with the template's document, fields and signing order. recipients holds one person for each of the template's roles, in the template's order, and each signs, approves or gets a copy as the role in their place does. A role that signs in person takes its host's address in host_email, and no other role takes one. Any other template answers not_found. An org's envelopes are limited, and so are those to one recipient's address: past a limit the answer is rate_limit_exceeded, with Retry-After. A request sent again within 24 hours with the same Idempotency-Key and body is answered with the first response and its X-Request-Id.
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
     - Makes a session for a signer whose turn has come, in an envelope that is open, and answers with the embed_url to frame at origin: it opens once, until expires_at. A signer who signs in person, whose recipient names a host_email, has no signing session: the host's link opens their page, and the request answers invalid_request. At most 50 sessions are made for a signer in an envelope; past that, 409 conflict. A request sent again within 24 hours with the same Idempotency-Key and body is answered with the first response and its X-Request-Id, embed_url null. At each end it shows, the frame posts {"type":"xipsign.signing.ended","session_id","envelope_id","outcome"} to window.parent, targeted at origin, with outcome one of signed, approved, declined, handed_off, expired, closed, not_your_turn, code_locked, gone, envelope_id null on gone. Check the message's origin and its source frame, and take the signed webhook as the outcome: the message carries no proof.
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
     Add a webhook
     
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func createWebhook(idempotencyKey: String, createWebhook: CreateWebhook, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> WebhookCreated {
        return try await createWebhookWithRequestBuilder(idempotencyKey: idempotencyKey, createWebhook: createWebhook, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Add a webhook
     - POST /webhooks
     - Takes the access token of an app a person connected, never an API key. The webhook is sent the events it names, of the live envelopes of the organization the app was connected in. A person's app holds at most 50 webhooks; past that, 409 conflict. A webhook is removed when the app is disconnected or the person leaves the organization, and when its address answers 410. A request sent again within 24 hours with the same Idempotency-Key and body is answered with the first response and its X-Request-Id, secret null.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func createWebhookWithRequestBuilder(idempotencyKey: String, createWebhook: CreateWebhook, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<WebhookCreated> {
        let localVariablePath = "/webhooks"
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters = JSONEncodingHelper.encodingParameters(forEncodableObject: createWebhook, codableHelper: apiConfiguration.codableHelper)

        let localVariableUrlComponents = URLComponents(string: localVariableURLString)

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            "Content-Type": "application/json",
            "Idempotency-Key": idempotencyKey.asParameter(codableHelper: apiConfiguration.codableHelper),
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<WebhookCreated>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

        return localVariableRequestBuilder.init(method: "POST", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
    }

    /**
     Remove a webhook
     
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func deleteWebhook(id: String, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) {
        return try await deleteWebhookWithRequestBuilder(id: id, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Remove a webhook
     - DELETE /webhooks/{id}
     - Takes the access token of the app that added the webhook.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func deleteWebhookWithRequestBuilder(id: String, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<Void> {
        var localVariablePath = "/webhooks/{id}"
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

        let localVariableRequestBuilder: RequestBuilder<Void>.Type = apiConfiguration.requestBuilderFactory.getNonDecodableBuilder()

        return localVariableRequestBuilder.init(method: "DELETE", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
    }

    /**
     Retrieve the connection
     
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func getConnection(apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> Connection {
        return try await getConnectionWithRequestBuilder(apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Retrieve the connection
     - GET /connection
     - Takes the access token of an app a person connected, never an API key.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func getConnectionWithRequestBuilder(apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<Connection> {
        let localVariablePath = "/connection"
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters: [String: any Sendable]? = nil

        let localVariableUrlComponents = URLComponents(string: localVariableURLString)

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            :
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<Connection>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

        return localVariableRequestBuilder.init(method: "GET", URLString: (localVariableUrlComponents?.string ?? localVariableURLString), parameters: localVariableParameters, headers: localVariableHeaderParameters, requiresAuthentication: false, apiConfiguration: apiConfiguration)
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
     - Reads an envelope of the key's org and environment. Any other envelope answers not_found. An envelope every signer has signed and every approver has approved is signed until its seal is made, and completed after; with a signer or an approver still to act it is sent. A recipient's status can end handed_off, where a signer or an approver passed their turn to another person: handed_off_to names that person, who is a recipient of their own with the same order, so two recipients can share one order, and an envelope can hold more recipients than the request that made it named. While it is signed, seal_failure holds the code and the time of the last try that did not finish, and is null before one fails and once it is completed; XipSign tries again. The codes: credential_unconfigured, no signing key is set for the environment of the envelope; signer_unavailable, the signing key did not answer; signer_certificate_invalid, the signing certificate cannot be used; timestamp_missing, no timestamp was given; timestamp_invalid, a timestamp given did not verify; signature_invalid, the signature did not verify; signature_too_large, the signature did not fit in the file; document_altered, the sealed file did not begin with the file sealed; document_unreadable, the document is not a readable PDF; document_missing, the stored document is missing or is not the one recorded; storage_unavailable, the document store did not answer; ledger_unverified, the envelope's record did not verify; fields_mismatch, a field's value is not the one the record holds; final_document_invalid, the final document cannot be drawn. Once it is completed, sealed_copy holds the size, the SHA-256 and the time of its sealed copy, and is null before.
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
     - Answers a link to download the sealed copy of a completed envelope of the key's org and environment, with its size_bytes and sha256, which the downloaded file is checked against. The file is one PDF: the signed document, then the pages of any file a signer attached, then its certificate of completion as its last pages. The link is good until expires_at and stops at once if the key is revoked. An envelope that is not completed answers conflict, and any other answers not_found.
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

    /**
     Retrieve an envelope waiting on the person
     
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func getSigningRequest(id: String, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> SigningRequest {
        return try await getSigningRequestWithRequestBuilder(id: id, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Retrieve an envelope waiting on the person
     - GET /signing-requests/{id}
     - Takes the access token of an app a person connected, never an API key, and answers only while the app holds a signing limit the person approved: without one, 403 signing_limit_required. The envelopes are those sent to the address the person proved when they approved the limit, from any sender, that are open and wait on the person's signature now. An envelope whose org asks for an emailed code is not among them. Reads one with its documents and the fields the person fills; any other envelope answers not_found. Its filled member holds what the sender and the signers who have signed already filled in on the documents, a signature or initials given as the signer's name and a hash, and an attached file by its name alone. The linked files do not show these, so show them to the person before they sign; the envelope's ledger records them as shown through the app. A field the sender tied to a checkbox of the person's with shown_when, whose field_id is the checkbox's field ID, shows only while that checkbox is checked where checked is true, or is not checked where checked is false: a field that does not show takes no entry. Each document has a link on the files host, and reading its bytes through the link is recorded in the envelope's ledger as a view made through the app, naming the app and the limit.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func getSigningRequestWithRequestBuilder(id: String, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<SigningRequest> {
        var localVariablePath = "/signing-requests/{id}"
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

        let localVariableRequestBuilder: RequestBuilder<SigningRequest>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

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
     List the envelopes waiting on the person
     
     - parameter limit: (query)  (optional, default to 20)
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func listSigningRequests(startingAfter: String? = nil, endingBefore: String? = nil, limit: Int? = nil, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> SigningRequestPage {
        return try await listSigningRequestsWithRequestBuilder(startingAfter: startingAfter, endingBefore: endingBefore, limit: limit, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     List the envelopes waiting on the person
     - GET /signing-requests
     - Takes the access token of an app a person connected, never an API key, and answers only while the app holds a signing limit the person approved: without one, 403 signing_limit_required. The envelopes are those sent to the address the person proved when they approved the limit, from any sender, that are open and wait on the person's signature now. An envelope whose org asks for an emailed code is not among them.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter limit: (query)  (optional, default to 20)
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func listSigningRequestsWithRequestBuilder(startingAfter: String? = nil, endingBefore: String? = nil, limit: Int? = nil, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<SigningRequestPage> {
        let localVariablePath = "/signing-requests"
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters: [String: any Sendable]? = nil

        var localVariableUrlComponents = URLComponents(string: localVariableURLString)
        localVariableUrlComponents?.queryItems = APIHelper.mapValuesToQueryItems([
            "starting_after": (wrappedValue: startingAfter?.asParameter(codableHelper: apiConfiguration.codableHelper), isExplode: true),
            "ending_before": (wrappedValue: endingBefore?.asParameter(codableHelper: apiConfiguration.codableHelper), isExplode: true),
            "limit": (wrappedValue: limit?.asParameter(codableHelper: apiConfiguration.codableHelper), isExplode: true),
        ])

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            :
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<SigningRequestPage>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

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
     Sign the envelope as the person
     
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    @available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
    open class func signSigningRequest(id: String, idempotencyKey: String, signSigningRequest: SignSigningRequest, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) async throws(ErrorResponse) -> Signed {
        return try await signSigningRequestWithRequestBuilder(id: id, idempotencyKey: idempotencyKey, signSigningRequest: signSigningRequest, apiConfiguration: apiConfiguration).execute().body
    }

    /**
     Sign the envelope as the person
     - POST /signing-requests/{id}/sign
     - Takes the access token of an app a person connected, never an API key, and answers only while the app holds a signing limit the person approved: without one, 403 signing_limit_required. The envelopes are those sent to the address the person proved when they approved the limit, from any sender, that are open and wait on the person's signature now. An envelope whose org asks for an emailed code is not among them. Signs the person's turn on one: XipSign types the name the sender gave the recipient as the signature, and as the initials where the envelope has an initials field, so no mark is sent. Exactly one of instruction and reference is required: the text of what the person told the app, or the app's own reference to it, which the record keeps with the app and the limit. An envelope that is not the person's to sign now answers not_found, a name the typed signature cannot draw answers mark_invalid, a field the person must fill and the request leaves empty answers field_value_required, and an entry that does not fit its field answers field_entry_invalid, each recording nothing. A field the sender tied to a checkbox of the person's with shown_when, whose field_id is the checkbox's field ID, shows only while that checkbox is checked where checked is true, or is not checked where checked is false: a field that does not show needs no value, and an entry for one answers field_entry_invalid. A field of kind attachment takes its file on XipSign's page alone, so a turn where one shows is signed there: the request answers field_value_required, recording nothing. A request sent again within 24 hours with the same Idempotency-Key is answered with the first response and its X-Request-Id.
     - responseHeaders: [Xip-Version(String), X-Request-Id(String), X-RateLimit-Limit(Int64), X-RateLimit-Remaining(Int64), X-RateLimit-Reset(Int64)]
     - parameter idempotencyKey: (header) A key you make for this request, at most 255 characters. 
     - parameter apiConfiguration: The configuration for the http request.
     */
    open class func signSigningRequestWithRequestBuilder(id: String, idempotencyKey: String, signSigningRequest: SignSigningRequest, apiConfiguration: XipSignSDKAPIConfiguration = XipSignSDKAPIConfiguration.shared) -> RequestBuilder<Signed> {
        var localVariablePath = "/signing-requests/{id}/sign"
        let idPreEscape = "\(APIHelper.mapValueToPathItem(id))"
        let idPostEscape = idPreEscape.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(CharacterSet(charactersIn: "/"))) ?? ""
        localVariablePath = localVariablePath.replacingOccurrences(of: "{id}", with: idPostEscape, options: .literal, range: nil)
        let localVariableURLString = apiConfiguration.basePath + localVariablePath
        let localVariableParameters = JSONEncodingHelper.encodingParameters(forEncodableObject: signSigningRequest, codableHelper: apiConfiguration.codableHelper)

        let localVariableUrlComponents = URLComponents(string: localVariableURLString)

        let localVariableNillableHeaders: [String: (any Sendable)?] = [
            "Content-Type": "application/json",
            "Idempotency-Key": idempotencyKey.asParameter(codableHelper: apiConfiguration.codableHelper),
        ]

        let localVariableHeaderParameters = APIHelper.rejectNilHeaders(localVariableNillableHeaders)

        let localVariableRequestBuilder: RequestBuilder<Signed>.Type = apiConfiguration.requestBuilderFactory.getBuilder()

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
