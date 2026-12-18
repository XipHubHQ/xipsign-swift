import Foundation

extension XipSignClient {

    /// Convert a document to a PDF
    ///
    /// Turns a file into a PDF and answers it as an envelope's document, to send as documents[0] of the create request. The name's extension says the format, one of .doc .docx .docm .dot .dotx .dotm .rtf .txt .htm .html .wpd .xls .xlsx .xlsm .csv .ppt .pptx .pptm .pps .ppsx .pot .potx .jpg .jpeg .png .gif .bmp .tif .tiff, and the bytes must be of that kind. The file and the PDF are each at most 25 MiB, which the request and the answer hold as base64. The answer's name is the file's with .pdf in place of its extension. A request sent again converts again. The envelope's document is XipSign's copy of this PDF: place the fields by position on its pages.
    public func convertDocument(convertDocument: ConvertDocument) async throws(ErrorResponse) -> ConvertedDocument {
        try await call { () async throws(ErrorResponse) -> ConvertedDocument in
            try await XipSignAPI.convertDocument(convertDocument: convertDocument, apiConfiguration: configuration)
        }
    }

    /// Create a draft
    ///
    /// Reads each document from its url once and keeps it: an https link on a public host, answering 200 with a PDF of at most 25 MiB whose SHA-256 is sha256. XipSign keeps its own copy of the document, which the signer is shown and which is sealed: the envelope's documents give that copy's size_bytes and sha256. A document is at most 2000 pages. One XipSign does not take answers invalid_request, whose details give its place as document and a reason: unreadable, signed, too_many_pages. Send the person to prepare_url, which opens the draft in the web app for sender_email, signed in and a member of the key's org: the first time before expires_at, and for that person alone after. The envelope they send has the draft's id and the key's mode, so getEnvelope and getSealedCopy read it and the org's webhooks of that mode are told of it. An org's drafts are limited: past the limit the answer is rate_limit_exceeded, with Retry-After. A request sent again within 24 hours with the same Idempotency-Key and body is answered with the first response and its X-Request-Id, prepare_url null.
    public func createDraft(idempotencyKey: String, createDraft: CreateDraft) async throws(ErrorResponse) -> DraftCreated {
        try await call { () async throws(ErrorResponse) -> DraftCreated in
            try await XipSignAPI.createDraft(idempotencyKey: idempotencyKey, createDraft: createDraft, apiConfiguration: configuration)
        }
    }

    /// Create an envelope
    ///
    /// The document is at most 25 MiB, which the request holds as base64. XipSign keeps its own copy of the document, which the signer is shown and which is sealed: the envelope's documents give that copy's size_bytes and sha256. A document is at most 2000 pages. One XipSign does not take answers invalid_request, whose details give its place as document and a reason: unreadable, signed, too_many_pages. An org's envelopes are limited, and so are those to one recipient's address: past a limit the answer is rate_limit_exceeded, with Retry-After. A request sent again within 24 hours with the same Idempotency-Key and body is answered with the first response and its X-Request-Id.
    public func createEnvelope(idempotencyKey: String, createEnvelope: CreateEnvelope) async throws(ErrorResponse) -> EnvelopeCreated {
        try await call { () async throws(ErrorResponse) -> EnvelopeCreated in
            try await XipSignAPI.createEnvelope(idempotencyKey: idempotencyKey, createEnvelope: createEnvelope, apiConfiguration: configuration)
        }
    }

    /// Create an envelope from a template
    ///
    /// Creates an envelope from a template of the key's org, with the template's document, fields and signing order. recipients holds one person for each of the template's roles, in the template's order, and each signs or gets a copy as the role in their place does. Any other template answers not_found. An org's envelopes are limited, and so are those to one recipient's address: past a limit the answer is rate_limit_exceeded, with Retry-After. A request sent again within 24 hours with the same Idempotency-Key and body is answered with the first response and its X-Request-Id.
    public func createEnvelopeFromTemplate(id: String, idempotencyKey: String, createEnvelopeFromTemplate: CreateEnvelopeFromTemplate) async throws(ErrorResponse) -> EnvelopeCreated {
        try await call { () async throws(ErrorResponse) -> EnvelopeCreated in
            try await XipSignAPI.createEnvelopeFromTemplate(id: id, idempotencyKey: idempotencyKey, createEnvelopeFromTemplate: createEnvelopeFromTemplate, apiConfiguration: configuration)
        }
    }

    /// Create a signing session
    ///
    /// Makes a session for a signer whose turn has come, in an envelope that is open, and answers with the embed_url to frame at origin: it opens once, until expires_at. At most 50 sessions are made for a signer in an envelope; past that, 409 conflict. A request sent again within 24 hours with the same Idempotency-Key and body is answered with the first response and its X-Request-Id, embed_url null. At each end it shows, the frame posts {"type":"xipsign.signing.ended","session_id","envelope_id","outcome"} to window.parent, targeted at origin, with outcome one of signed, declined, expired, closed, not_your_turn, code_locked, gone, envelope_id null on gone. Check the message's origin and its source frame, and take the signed webhook as the outcome: the message carries no proof.
    public func createSigningSession(id: String, idempotencyKey: String, createSigningSession: CreateSigningSession) async throws(ErrorResponse) -> SigningSession {
        try await call { () async throws(ErrorResponse) -> SigningSession in
            try await XipSignAPI.createSigningSession(id: id, idempotencyKey: idempotencyKey, createSigningSession: createSigningSession, apiConfiguration: configuration)
        }
    }

    /// Retrieve an envelope
    ///
    /// Reads an envelope of the key's org and environment. Any other envelope answers not_found. An envelope every signer has signed is signed until its seal is made, and completed after. While it is signed, seal_failure holds the code and the time of the last try that did not finish, and is null before one fails and once it is completed; XipSign tries again. The codes: credential_unconfigured, no signing key is set for the environment of the envelope; signer_unavailable, the signing key did not answer; signer_certificate_invalid, the signing certificate cannot be used; timestamp_missing, no timestamp was given; timestamp_invalid, a timestamp given did not verify; signature_invalid, the signature did not verify; signature_too_large, the signature did not fit in the file; document_altered, the sealed file did not begin with the file sealed; document_unreadable, the document is not a readable PDF; document_missing, the stored document is missing or is not the one recorded; storage_unavailable, the document store did not answer; ledger_unverified, the envelope's record did not verify; fields_mismatch, a field's value is not the one the record holds; final_document_invalid, the final document cannot be drawn. Once it is completed, sealed_copy holds the size, the SHA-256 and the time of its sealed copy, and is null before.
    public func getEnvelope(id: String) async throws(ErrorResponse) -> Envelope {
        try await call { () async throws(ErrorResponse) -> Envelope in
            try await XipSignAPI.getEnvelope(id: id, apiConfiguration: configuration)
        }
    }

    /// Retrieve an envelope's sealed copy
    ///
    /// Answers a link to download the sealed copy of a completed envelope of the key's org and environment, with its size_bytes and sha256, which the downloaded file is checked against. The file is one PDF: the signed document with its certificate of completion as its last pages. The link is good until expires_at and stops at once if the key is revoked. An envelope that is not completed answers conflict, and any other answers not_found.
    public func getSealedCopy(id: String) async throws(ErrorResponse) -> SealedCopyDownload {
        try await call { () async throws(ErrorResponse) -> SealedCopyDownload in
            try await XipSignAPI.getSealedCopy(id: id, apiConfiguration: configuration)
        }
    }

    /// List envelopes
    ///
    /// Lists the envelopes of the key's org and environment. Newest first, 20 a page where limit is not sent. starting_after takes a page's next_cursor and ending_before its previous_cursor, with the same state and search.
    public func listEnvelopes(state: XipSignAPI.State_listEnvelopes? = nil, startingAfter: String? = nil, endingBefore: String? = nil, limit: Int? = nil) async throws(ErrorResponse) -> EnvelopePage {
        try await call { () async throws(ErrorResponse) -> EnvelopePage in
            try await XipSignAPI.listEnvelopes(state: state, startingAfter: startingAfter, endingBefore: endingBefore, limit: limit, apiConfiguration: configuration)
        }
    }

    /// Search envelopes
    ///
    /// Finds the envelopes of the key's org and environment whose title, or a recipient's name or email address, holds q, in any case. Newest first, 20 a page where limit is not sent. starting_after takes a page's next_cursor and ending_before its previous_cursor, with the same state and search.
    public func searchEnvelopes(searchEnvelopes: SearchEnvelopes) async throws(ErrorResponse) -> EnvelopePage {
        try await call { () async throws(ErrorResponse) -> EnvelopePage in
            try await XipSignAPI.searchEnvelopes(searchEnvelopes: searchEnvelopes, apiConfiguration: configuration)
        }
    }

    /// Void an envelope
    ///
    /// A request sent again within 24 hours with the same Idempotency-Key is answered with the first response and its X-Request-Id.
    public func voidEnvelope(id: String, idempotencyKey: String) async throws(ErrorResponse) -> EnvelopeVoided {
        try await call { () async throws(ErrorResponse) -> EnvelopeVoided in
            try await XipSignAPI.voidEnvelope(id: id, idempotencyKey: idempotencyKey, apiConfiguration: configuration)
        }
    }
}
