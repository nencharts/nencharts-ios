import SwiftUI
import UIKit

struct NenRgba: Equatable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double

    static let fallback = NenRgba(red: 0, green: 0, blue: 0, alpha: 1)

    private static let hexRadix = 16
    private static let channelMax = 255.0
    private static let shortHexMax = 4
    private static let opaqueHexLength = 6
    private static let alphaHexLength = 8
    private static let percent = 100.0
    private static let hexPrefix: Character = "#"
    private static let functionNames = ["rgba(", "rgb("]
    private static let functionEnd: Character = ")"
    private static let percentSign: Character = "%"
    private static let functionSeparators = CharacterSet(charactersIn: ", /")
    private static let minChannels = 3
    private static let alphaIndex = 3

    static func parse(_ text: String?) -> NenRgba? {
        let trimmed = (text ?? "").trimmingCharacters(in: .whitespaces)
        if trimmed.first == hexPrefix { return parseHex(String(trimmed.dropFirst())) }
        let lowered = trimmed.lowercased()
        guard let name = functionNames.first(where: { lowered.hasPrefix($0) }), lowered.last == functionEnd else { return nil }
        let inner = lowered.dropFirst(name.count).dropLast()
        let parts = inner.components(separatedBy: functionSeparators).filter { !$0.isEmpty }
        guard parts.count >= minChannels, parts.count <= alphaIndex + 1 else { return nil }
        let channels = parts.prefix(minChannels).compactMap { Double($0) }
        guard channels.count == minChannels else { return nil }
        let alpha = parts.count > alphaIndex ? parseAlpha(parts[alphaIndex]) : 1
        guard let alpha else { return nil }
        return NenRgba(red: channels[0], green: channels[1], blue: channels[2], alpha: alpha)
    }

    private static func parseAlpha(_ text: String) -> Double? {
        if text.last == percentSign { return Double(text.dropLast()).map { $0 / percent } }
        return Double(text)
    }

    private static func parseHex(_ digits: String) -> NenRgba? {
        guard digits.allSatisfy({ $0.isHexDigit }) else { return nil }
        let full = digits.count <= shortHexMax ? digits.map { "\($0)\($0)" }.joined() : digits
        guard full.count == opaqueHexLength || full.count == alphaHexLength else { return nil }
        let characters = Array(full)
        let byte = { (start: Int) -> Double in
            Double(Int(String(characters[start..<start + 2]), radix: hexRadix) ?? 0)
        }
        return NenRgba(
            red: byte(0),
            green: byte(2),
            blue: byte(4),
            alpha: full.count == alphaHexLength ? byte(6) / channelMax : 1
        )
    }

    var cssText: String {
        if alpha >= 1 { return hexText }
        let channels = [red, green, blue].map { String(Int($0.rounded())) }.joined(separator: ", ")
        let shown = (alpha * Self.percent).rounded() / Self.percent
        return "rgba(\(channels), \(NenNumberText.text(shown)))"
    }

    var hexText: String {
        let hex = { (value: Double) -> String in
            let clamped = Int(max(0, min(Self.channelMax, value.rounded())))
            let digits = String(clamped, radix: Self.hexRadix)
            return digits.count == 1 ? "0" + digits : digits
        }
        return "#" + hex(red) + hex(green) + hex(blue)
    }

    var color: Color {
        Color(.sRGB, red: red / Self.channelMax, green: green / Self.channelMax, blue: blue / Self.channelMax, opacity: 1)
    }

    var opacityPercent: Int {
        Int((alpha * Self.percent).rounded())
    }

    static func from(_ color: Color) -> NenRgba {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return NenRgba(red: red * channelMax, green: green * channelMax, blue: blue * channelMax, alpha: 1)
    }
}
