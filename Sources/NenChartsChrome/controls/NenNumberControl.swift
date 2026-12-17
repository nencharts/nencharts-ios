import SwiftUI

/// How a number control draws: with or without its −/+ steppers, with a unit inside the field at its right end, and with `valueText` in place of the number while the field is not being edited.
public struct NenNumberOptions: Equatable {
    public var hasSteppers: Bool
    public var unit: String?
    public var valueText: String?

    /// Creates the options; the default draws the field with its steppers and no unit.
    public init(hasSteppers: Bool = true, unit: String? = nil, valueText: String? = nil) {
        self.hasSteppers = hasSteppers
        self.unit = unit
        self.valueText = valueText
    }
}

struct NenNumberControl: View {
    let max: Double?
    let min: Double?
    let nullable: Bool
    let placeholder: String?
    let step: Double?
    let value: Double?
    var options = NenNumberOptions()
    let act: (Any) -> Void

    @Environment(\.nenTheme) private var theme

    private enum Constant {
        static let defaultStep = 1.0
        static let autoPlaceholder = "Auto"
        static let decrease = "Decrease"
        static let increase = "Increase"
        static let thousandsSeparator = ","
        static let decreaseGlyph = "−"
        static let increaseGlyph = "+"
    }

    private var spec: NenSpec { NenSpec(kind: "number", theme: theme) }

    private var shownText: String {
        guard let value, value.isFinite else { return "" }
        return NenNumberText.text(value)
    }

    var body: some View {
        HStack(spacing: 0) {
            NenDraftField(
                spec: spec,
                part: "field",
                shown: shownText,
                placeholder: placeholder ?? (nullable ? Constant.autoPlaceholder : ""),
                keyboard: .numbersAndPunctuation,
                unit: options.unit,
                unfocusedText: options.valueText,
                isTrailing: !options.hasSteppers,
                identifier: "number.field",
                commit: commit
            )
            if options.hasSteppers {
                stepper(Constant.decreaseGlyph, direction: -1, name: Constant.decrease)
                stepper(Constant.increaseGlyph, direction: 1, name: Constant.increase)
            }
        }
        .nenIdentifier("number")
    }

    private func stepper(_ glyph: String, direction: Double, name: String) -> some View {
        Button {
            let base = value ?? min ?? 0
            act(NenStepMath.clamp(NenStepMath.stepBy(base, direction * (step ?? Constant.defaultStep)), min: min, max: max))
        } label: {
            Text(glyph)
        }
        .buttonStyle(NenPressStyle(spec: spec, part: "button"))
        .accessibilityLabel(name)
        .nenIdentifier("number." + name.lowercased())
    }

    private func commit(_ text: String) -> String {
        let plain = options.valueText == nil ? text : text.replacingOccurrences(of: Constant.thousandsSeparator, with: "")
        let trimmed = plain.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            guard nullable else { return shownText }
            act(NSNull())
            return ""
        }
        guard let parsed = Double(trimmed), parsed.isFinite else { return shownText }
        let next = NenStepMath.clamp(parsed, min: min, max: max)
        if next != value { act(next) }
        return NenNumberText.text(next)
    }
}
