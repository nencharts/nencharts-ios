import SwiftUI

enum NenCssColor {
    private static let hexPrefix = "#"
    private static let hexRadix = 16
    private static let rgbHexDigits = 6
    private static let rgbaHexDigits = 8
    private static let hexChannelDigits = 2
    private static let channelMax = 255.0
    private static let functionOpen: Character = "("
    private static let functionClose: Character = ")"
    private static let argumentSeparator: Character = ","
    private static let channelCount = 3
    private static let opaque = 1.0

    static func parse(_ css: String) -> Color? {
        let text = css.trimmingCharacters(in: .whitespaces)
        if text.hasPrefix(hexPrefix) {
            return parseHex(String(text.dropFirst(hexPrefix.count)))
        }
        return parseFunction(text)
    }

    private static func parseHex(_ digits: String) -> Color? {
        guard digits.count == rgbHexDigits || digits.count == rgbaHexDigits else { return nil }
        let channels = stride(from: 0, to: digits.count, by: hexChannelDigits).compactMap { start -> Double? in
            let begin = digits.index(digits.startIndex, offsetBy: start)
            let end = digits.index(begin, offsetBy: hexChannelDigits)
            return Int(digits[begin..<end], radix: hexRadix).map { Double($0) / channelMax }
        }
        guard channels.count == digits.count / hexChannelDigits else { return nil }
        return Color(.sRGB, red: channels[0], green: channels[1], blue: channels[2], opacity: channels.count > channelCount ? channels[channelCount] : opaque)
    }

    private static func parseFunction(_ text: String) -> Color? {
        guard let open = text.firstIndex(of: functionOpen), let close = text.lastIndex(of: functionClose), open < close else { return nil }
        let values = text[text.index(after: open)..<close]
            .split(separator: argumentSeparator)
            .compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
        guard values.count >= channelCount else { return nil }
        return Color(
            .sRGB,
            red: values[0] / channelMax,
            green: values[1] / channelMax,
            blue: values[2] / channelMax,
            opacity: values.count > channelCount ? values[channelCount] : opaque
        )
    }
}
