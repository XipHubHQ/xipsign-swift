/// What the specs make up. No value here is a real one.
enum Answers {
    static let key = "key-for-specs"
    static let otherKey = "another-for-specs"
    /// A connected app's access token.
    static let token = "token-" + String(repeating: "t", count: 40)
    static let id = "01JCB5K2M3N4P5Q6R7S8T9V0W1"
    static let once = "made-once-1"
    /// An address an answer holds, which opens what it names with no key.
    static let address = "https://files.example.com/open?signature=example-address"
    /// A proxy the environment names.
    static let proxy = "http://proxy.example.com:3128"

    static func refusal(_ code: String) -> String {
        #"{"error":{"code":"\#(code)","message":"What the API says.","details":[],"request_id":"req_spec"}}"#
    }
}
