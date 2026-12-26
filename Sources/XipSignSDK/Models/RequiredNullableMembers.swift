// Written by scripts/generate.sh from openapi.json. Each of these models holds a member the API's
// document requires that may be null, which Swift's own decoding would read as nil where an answer
// leaves it out: here null is nil, and an answer that leaves the member out can't be read. Do not edit.

import Foundation

extension DraftCreated {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            id: container.decode(String.self, forKey: .id),
            prepareUrl: container.decode(String?.self, forKey: .prepareUrl),
            expiresAt: container.decode(Date.self, forKey: .expiresAt)
        )
    }
}

extension Envelope {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            id: container.decode(String.self, forKey: .id),
            title: container.decode(String.self, forKey: .title),
            status: container.decode(String.self, forKey: .status),
            sealFailure: container.decode(EnvelopeSealFailure?.self, forKey: .sealFailure),
            sealedCopy: container.decode(EnvelopeSealedCopy?.self, forKey: .sealedCopy),
            routing: container.decode(String.self, forKey: .routing),
            createdAt: container.decode(Date.self, forKey: .createdAt),
            expiresAt: container.decode(Date.self, forKey: .expiresAt),
            documents: container.decode([EnvelopeDocumentsInner].self, forKey: .documents),
            recipients: container.decode([EnvelopeRecipientsInner].self, forKey: .recipients),
            recipientId: container.decodeIfPresent(String.self, forKey: .recipientId)
        )
    }
}

extension EnvelopeCreatedRecipientsInner {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            id: container.decode(String.self, forKey: .id),
            order: container.decode(Int64.self, forKey: .order),
            name: container.decode(String.self, forKey: .name),
            email: container.decode(String.self, forKey: .email),
            role: container.decode(String.self, forKey: .role),
            hostEmail: container.decode(String?.self, forKey: .hostEmail)
        )
    }
}

extension EnvelopePage {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            data: container.decode([EnvelopePageDataInner].self, forKey: .data),
            hasMore: container.decode(Bool.self, forKey: .hasMore),
            nextCursor: container.decode(String?.self, forKey: .nextCursor),
            previousCursor: container.decode(String?.self, forKey: .previousCursor)
        )
    }
}

extension EnvelopePageDataInner {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            id: container.decode(String.self, forKey: .id),
            title: container.decode(String.self, forKey: .title),
            status: container.decode(String.self, forKey: .status),
            recipients: container.decode([String].self, forKey: .recipients),
            waitingOn: container.decode([String].self, forKey: .waitingOn),
            declinedBy: container.decode(String?.self, forKey: .declinedBy),
            updatedAt: container.decode(Date.self, forKey: .updatedAt),
            state: container.decode(String.self, forKey: .state)
        )
    }
}

extension EnvelopeRecipientsInner {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            id: container.decode(String.self, forKey: .id),
            order: container.decode(Int64.self, forKey: .order),
            name: container.decode(String.self, forKey: .name),
            email: container.decode(String.self, forKey: .email),
            role: container.decode(String.self, forKey: .role),
            hostEmail: container.decode(String?.self, forKey: .hostEmail),
            status: container.decode(String.self, forKey: .status),
            signedAt: container.decode(Date?.self, forKey: .signedAt),
            approvedAt: container.decode(Date?.self, forKey: .approvedAt),
            declinedAt: container.decode(Date?.self, forKey: .declinedAt),
            declineReason: container.decode(String?.self, forKey: .declineReason),
            handedOffAt: container.decode(Date?.self, forKey: .handedOffAt),
            handedOffTo: container.decode(String?.self, forKey: .handedOffTo)
        )
    }
}

extension SigningRequestFieldsInner {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            id: container.decode(String.self, forKey: .id),
            kind: container.decode(String.self, forKey: .kind),
            documentId: container.decode(String.self, forKey: .documentId),
            page: container.decode(Int64.self, forKey: .page),
            x: container.decode(Int64.self, forKey: .x),
            y: container.decode(Int64.self, forKey: .y),
            width: container.decode(Int64.self, forKey: .width),
            height: container.decode(Int64.self, forKey: .height),
            text: container.decode(String?.self, forKey: .text),
            checked: container.decode(Bool?.self, forKey: .checked),
            shownWhen: container.decode(SigningRequestFieldsInnerShownWhen?.self, forKey: .shownWhen),
            label: container.decode(String?.self, forKey: .label),
            attached: container.decode(SigningRequestFieldsInnerAttached?.self, forKey: .attached),
            maxBytes: container.decode(Int64?.self, forKey: .maxBytes)
        )
    }
}

extension SigningRequestPage {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            data: container.decode([SigningRequestPageDataInner].self, forKey: .data),
            hasMore: container.decode(Bool.self, forKey: .hasMore),
            nextCursor: container.decode(String?.self, forKey: .nextCursor),
            previousCursor: container.decode(String?.self, forKey: .previousCursor)
        )
    }
}

extension SigningSession {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            id: container.decode(String.self, forKey: .id),
            envelopeId: container.decode(String.self, forKey: .envelopeId),
            recipientId: container.decode(String.self, forKey: .recipientId),
            origin: container.decode(String.self, forKey: .origin),
            embedUrl: container.decode(String?.self, forKey: .embedUrl),
            expiresAt: container.decode(Date.self, forKey: .expiresAt)
        )
    }
}

extension WebhookCreated {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            id: container.decode(String.self, forKey: .id),
            url: container.decode(String.self, forKey: .url),
            events: container.decode([String].self, forKey: .events),
            createdAt: container.decode(Date.self, forKey: .createdAt),
            secret: container.decode(String?.self, forKey: .secret)
        )
    }
}
