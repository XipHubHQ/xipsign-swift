import Foundation

/// The one form the API writes a time in: RFC 3339's date, time and offset, as the document's pattern
/// for every time has it. A text in any other form, a bare day among them, is read as no time.
enum DateTimeForm {
    /// The document's pattern for a time, its `\d` written `[0-9]`: the document's takes ASCII digits
    /// alone, where `NSRegularExpression`'s `\d` takes any script's.
    static let pattern = #"^(?:(?:[0-9][0-9][2468][048]|[0-9][0-9][13579][26]|[0-9][0-9]0[48]|[02468][048]00|[13579][26]00)-02-29|[0-9]{4}-(?:(?:0[13578]|1[02])-(?:0[1-9]|[12][0-9]|3[01])|(?:0[469]|11)-(?:0[1-9]|[12][0-9]|30)|(?:02)-(?:0[1-9]|1[0-9]|2[0-8])))T(?:(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9](?:\.[0-9]+)?(?:Z|([+-](?:[01][0-9]|2[0-3]):[0-5][0-9])))$"#

    private static let form = try? NSRegularExpression(pattern: pattern)

    /// Whether the whole text is a time of the document's form.
    static func holds(_ text: String) -> Bool {
        guard let form = DateTimeForm.form else {
            return false
        }
        let whole = NSRange(text.startIndex..., in: text)
        return form.firstMatch(in: text, range: whole)?.range == whole
    }
}
