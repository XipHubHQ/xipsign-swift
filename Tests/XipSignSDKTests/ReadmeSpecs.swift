import Foundation
import Testing

/// The README's samples are the test target's Samples, which every build of the specs compiles,
/// word for word and in their order.
struct ReadmeSpecs {
    @Test func theREADMEsSamplesAreTheOnesTheBuildCompiles() throws {
        let readme = try String(contentsOf: Document.repository.appendingPathComponent("README.md"), encoding: .utf8)
        let blocks = readme.components(separatedBy: "```swift\n").dropFirst().map {
            $0.components(separatedBy: "```\n")[0]
        }
        let samples = try ["SendADocument.swift", "VerifyAWebhook.swift"].map {
            let file = Document.repository.appendingPathComponent("Tests/XipSignSDKTests/Samples/" + $0)
            return try String(contentsOf: file, encoding: .utf8)
        }
        #expect(blocks == samples)
    }
}
