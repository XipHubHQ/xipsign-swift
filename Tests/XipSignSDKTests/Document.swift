// The API's document, openapi.json at the repository's root, as far as the specs read it: each
// operation the SDK offers, what its request is made of, the document's own examples, and the members
// an answer must hold that may be null.

import Foundation

struct OfferedOperation: Sendable {
    let id: String
    let method: String
    let path: String
    /// What the specs send it with: an API key, or, where the operation takes no key, a connected app's
    /// access token.
    let credential: String
    /// Each query parameter's name, with the values it takes where the document names them.
    let query: [String: [String]]
    /// Whether it takes an Idempotency-Key.
    let idempotent: Bool
    /// The document's example of the request's body, empty where it takes none.
    let request: Data
    let status: Int
    /// The document's example of the answer, empty where the answer has no body.
    let answer: Data
    /// Each member the answer must hold that may be null, at any depth, by its path: each name, "[]"
    /// standing for each item of a list.
    let mayBeNull: [[String]]
    let headers: [String: String]

    /// What a request sends that the document doesn't ask for, or lacks that it does.
    func misfits(of sent: StandInRequest) -> [String] {
        var found: [String] = []
        if sent.method != method {
            found.append("method \(sent.method)")
        }
        let parts = URLComponents(url: sent.url, resolvingAgainstBaseURL: false)
        let expected = "/" + path.split(separator: "/")
            .map { $0.hasPrefix("{") ? Answers.id : String($0) }
            .joined(separator: "/")
        if !sent.url.absoluteString.hasPrefix(Document.server + "/") || parts?.path != expected {
            found.append("address \(sent.url)")
        }
        let items = parts?.queryItems ?? []
        if items.map(\.name).sorted() != query.keys.sorted() {
            found.append("query \(items.map(\.name).sorted())")
        }
        for item in items {
            if let values = query[item.name], !values.isEmpty, !values.contains(item.value ?? "") {
                found.append("query value of \(item.name)")
            }
        }
        let headers: [(String, String?)] = [
            ("Authorization", "Bearer " + credential),
            ("Xip-Version", Document.version),
            ("Idempotency-Key", idempotent ? Answers.once : nil),
            ("Content-Type", request.isEmpty ? nil : "application/json"),
        ]
        for (name, value) in headers where sent.header(name) != value {
            found.append("header \(name)")
        }
        if Document.canonical(sent.body) != Document.canonical(request) {
            found.append("body \(Document.canonical(sent.body))")
        }
        return found
    }
}

enum Document {
    /// The repository's root, three levels above this file.
    static let repository = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()

    static var version: String {
        (read()["info"] as? [String: Any])?["version"] as? String ?? ""
    }

    static var server: String {
        (read()["servers"] as? [[String: Any]])?.first?["url"] as? String ?? ""
    }

    /// Each event the document sends a webhook, by its type.
    static var webhookTypes: [String] {
        (read()["webhooks"] as? [String: Any] ?? [:]).keys.sorted()
    }

    /// The document's example of the event of a type, or nothing where it sends none.
    static func webhookExample(_ type: String) -> Data {
        let webhook = (read()["webhooks"] as? [String: Any])?[type] as? [String: Any]
        let body = (webhook?["post"] as? [String: Any])?["requestBody"] as? [String: Any]
        let content = (body?["content"] as? [String: Any])?["application/json"] as? [String: Any]
        return written(content?["example"])
    }

    /// Each operation the SDK offers: every one an API key or a connected app's access token is taken by.
    static var offered: [OfferedOperation] {
        let document = read()
        let paths = document["paths"] as? [String: [String: Any]] ?? [:]
        var operations: [OfferedOperation] = []
        for (path, item) in paths {
            for (method, value) in item {
                guard let operation = value as? [String: Any], let id = operation["operationId"] as? String else {
                    continue
                }
                let security = (operation["security"] ?? document["security"]) as? [[String: Any]] ?? []
                let schemes = security.map { $0.keys.sorted() }
                if schemes != [["bearerAuth"]] && schemes != [["appToken"]] {
                    continue
                }
                let credential = schemes == [["appToken"]] ? Answers.token : Answers.key
                operations.append(
                    read(operation, id: id, method: method, path: path, credential: credential, in: document)
                )
            }
        }
        return operations.sorted { $0.id < $1.id }
    }

    /// The pattern the document gives a member of one of its schemas, or nil where it gives none.
    static func pattern(of member: String, in schema: String) -> String? {
        let schemas = (read()["components"] as? [String: Any])?["schemas"] as? [String: Any]
        let properties = (schemas?[schema] as? [String: Any])?["properties"] as? [String: Any]
        return (properties?[member] as? [String: Any])?["pattern"] as? String
    }

    /// The patterns of every member whose format is a date or a time, by that format.
    static var timePatterns: [String: Set<String>] {
        var found: [String: Set<String>] = [:]
        collectTimePatterns(in: read(), into: &found)
        return found
    }

    /// The names of the public functions a source file declares.
    static func publicFunctions(in file: String) throws -> [String] {
        try String(contentsOf: repository.appendingPathComponent(file), encoding: .utf8)
            .split(separator: "\n")
            .compactMap { line -> String? in
                let words = line.trimmingCharacters(in: .whitespaces)
                guard words.hasPrefix("public func ") else {
                    return nil
                }
                return String(words.dropFirst("public func ".count).prefix { $0 != "(" && $0 != "<" })
            }
    }

    /// One spelling of a body, so that two that say the same compare equal.
    static func canonical(_ data: Data) -> String {
        guard !data.isEmpty,
              let value = try? JSONSerialization.jsonObject(with: data),
              let written = try? JSONSerialization.data(withJSONObject: value, options: [.sortedKeys])
        else {
            return String(decoding: data, as: UTF8.self)
        }
        return String(decoding: written, as: UTF8.self)
    }

    /// The members of an example that what was read and written again no longer has.
    static func lost(from example: Data, in written: Data) throws -> [String] {
        lost(
            from: try JSONSerialization.jsonObject(with: example),
            in: try JSONSerialization.jsonObject(with: written),
            at: "answer"
        )
    }

    private static func lost(from example: Any, in written: Any?, at place: String) -> [String] {
        if let object = example as? [String: Any] {
            let other = written as? [String: Any] ?? [:]
            return object.flatMap { name, value -> [String] in
                if value is NSNull {
                    return []
                }
                guard let kept = other[name] else {
                    return [place + "." + name]
                }
                return lost(from: value, in: kept, at: place + "." + name)
            }
        }
        if let list = example as? [Any] {
            let other = written as? [Any] ?? []
            if other.count != list.count {
                return [place + " has another count"]
            }
            return list.indices.flatMap { lost(from: list[$0], in: other[$0], at: "\(place)[\($0)]") }
        }
        return []
    }

    /// Each member a schema of the document requires that may be null, at any depth, by its path.
    static func mayBeNull(inSchema name: String) -> [[String]] {
        mayBeNull(in: ["$ref": "#/components/schemas/" + name], at: [], in: read())
    }

    /// Each value at a member's path in an answer, one for each item of a list where the path says "[]".
    static func values(at path: [String], in value: Any) -> [Any] {
        guard let name = path.first else {
            return [value]
        }
        let rest = Array(path.dropFirst())
        if name == "[]" {
            return (value as? [Any] ?? []).flatMap { values(at: rest, in: $0) }
        }
        guard let member = (value as? [String: Any])?[name] else {
            return []
        }
        return values(at: rest, in: member)
    }

    /// An answer with the member at a path set to null, or left out, in each item of a list where the
    /// path says "[]".
    static func changing(_ path: [String], in value: Any, toNull: Bool) -> Any {
        guard let name = path.first else {
            return value
        }
        let rest = Array(path.dropFirst())
        if name == "[]" {
            return (value as? [Any] ?? []).map { changing(rest, in: $0, toNull: toNull) }
        }
        guard var object = value as? [String: Any] else {
            return value
        }
        if !rest.isEmpty {
            if let member = object[name] {
                object[name] = changing(rest, in: member, toNull: toNull)
            }
        } else if toNull {
            object[name] = NSNull()
        } else {
            object.removeValue(forKey: name)
        }
        return object
    }

    /// The members the schema `value` requires that may be null, each by its path from `path`. A member
    /// may be null where its type is a list that holds "null", or it is anyOf a schema and null.
    private static func mayBeNull(in value: Any?, at path: [String], in document: [String: Any]) -> [[String]] {
        let schema = followed(value, in: document)
        var found: [[String]] = []
        for choice in schema["anyOf"] as? [Any] ?? [] {
            found += mayBeNull(in: choice, at: path, in: document)
        }
        if let items = schema["items"] {
            found += mayBeNull(in: items, at: path + ["[]"], in: document)
        }
        let required = schema["required"] as? [String] ?? []
        for (name, member) in schema["properties"] as? [String: Any] ?? [:] {
            let held = followed(member, in: document)
            let types = held["type"] as? [String] ?? []
            let choices = held["anyOf"] as? [[String: Any]] ?? []
            let takesNull = types.contains("null") || choices.contains { $0["type"] as? String == "null" }
            if required.contains(name) && takesNull {
                found.append(path + [name])
            }
            found += mayBeNull(in: member, at: path + [name], in: document)
        }
        return found.sorted { $0.joined(separator: ".") < $1.joined(separator: ".") }
    }

    private static func read() -> [String: Any] {
        guard let data = try? Data(contentsOf: repository.appendingPathComponent("openapi.json")),
              let document = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            preconditionFailure("openapi.json could not be read.")
        }
        return document
    }

    private static func collectTimePatterns(in value: Any, into found: inout [String: Set<String>]) {
        if let object = value as? [String: Any] {
            if let format = object["format"] as? String, format == "date" || format == "date-time" {
                found[format, default: []].insert(object["pattern"] as? String ?? "")
            }
            for member in object.values {
                collectTimePatterns(in: member, into: &found)
            }
        } else if let list = value as? [Any] {
            for member in list {
                collectTimePatterns(in: member, into: &found)
            }
        }
    }

    /// What a member holds, followed where it is a reference.
    private static func followed(_ value: Any?, in document: [String: Any]) -> [String: Any] {
        let object = value as? [String: Any] ?? [:]
        guard let reference = object["$ref"] as? String else {
            return object
        }
        var found: Any? = document
        for part in reference.dropFirst("#/".count).split(separator: "/") {
            found = (found as? [String: Any])?[String(part)]
        }
        return followed(found, in: document)
    }

    private static func written(_ value: Any?) -> Data {
        guard let value, let data = try? JSONSerialization.data(withJSONObject: value) else {
            return Data()
        }
        return data
    }

    private static func read(
        _ operation: [String: Any],
        id: String,
        method: String,
        path: String,
        credential: String,
        in document: [String: Any]
    ) -> OfferedOperation {
        var query: [String: [String]] = [:]
        var idempotent = false
        for parameter in (operation["parameters"] as? [Any] ?? []).map({ followed($0, in: document) }) {
            let name = parameter["name"] as? String ?? ""
            if parameter["in"] as? String == "query" {
                query[name] = followed(parameter["schema"], in: document)["enum"] as? [String] ?? []
            }
            if parameter["in"] as? String == "header" && name == "Idempotency-Key" {
                idempotent = true
            }
        }
        let body = followed(followed(operation["requestBody"], in: document)["content"], in: document)
        let request = written((body["application/json"] as? [String: Any])?["example"])
        let responses = operation["responses"] as? [String: Any] ?? [:]
        let status = responses.keys.filter { $0.hasPrefix("2") }.sorted().first ?? ""
        let response = followed(responses[status], in: document)
        let content = response["content"] as? [String: Any] ?? [:]
        var answer = Data()
        var mayBeNull: [[String]] = []
        var headers: [String: String] = [:]
        if let json = content["application/json"] as? [String: Any] {
            answer = written(json["example"])
            mayBeNull = Document.mayBeNull(in: json["schema"], at: [], in: document)
            headers["Content-Type"] = "application/json"
        }
        return OfferedOperation(
            id: id,
            method: method.uppercased(),
            path: path,
            credential: credential,
            query: query,
            idempotent: idempotent,
            request: request,
            status: Int(status) ?? 0,
            answer: answer,
            mayBeNull: mayBeNull,
            headers: headers
        )
    }
}
