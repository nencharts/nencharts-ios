import SwiftUI

struct NenTimeRangesControl: View {
    let value: [[Int]]
    let act: (Any) -> Void

    @Environment(\.nenTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    private enum Constant {
        static let maxRanges = 5
        static let minRanges = 1
        static let minutesPerDay = 1440
        static let minutesPerHour = 60
        static let clockSeparator: Character = ":"
        static let hourDigits = 1...2
        static let minuteDigits = 2
        static let separator = "-"
        static let removeGlyph = "-"
        static let addGlyph = "+"
        static let addLabel = "Add range"
    }

    private var spec: NenSpec { NenSpec(kind: "timeRanges", theme: theme) }

    var body: some View {
        VStack(alignment: .leading, spacing: spec.style("root").gap) {
            ForEach(value.indices, id: \.self) { index in
                row(index)
            }
            if value.count < Constant.maxRanges {
                Button {
                    act(added())
                } label: {
                    Text(Constant.addGlyph)
                }
                .buttonStyle(NenPressStyle(spec: spec, part: "add"))
                .accessibilityLabel(Constant.addLabel)
                .nenIdentifier("timeRanges.add")
            }
        }
        .nenIdentifier("timeRanges")
    }

    private func row(_ index: Int) -> some View {
        let range = value[index]
        let number = index + 1
        return HStack(spacing: spec.style("row").gap) {
            clockField(range: range, index: index, side: 0, label: "Start \(number)")
            Text(Constant.separator).nenSurface(spec.style("separator", enabled: isEnabled))
            clockField(range: range, index: index, side: 1, label: "End \(number)")
            Button {
                act(value.enumerated().filter { $0.offset != index }.map { $0.element })
            } label: {
                Text(Constant.removeGlyph)
            }
            .buttonStyle(NenPressStyle(spec: spec, part: "remove"))
            .disabled(value.count <= Constant.minRanges)
            .accessibilityLabel("Remove range \(number)")
            .nenIdentifier("timeRanges.remove")
        }
    }

    private func clockField(range: [Int], index: Int, side: Int, label: String) -> some View {
        NenDraftField(
            spec: spec,
            part: "field",
            shown: formatClock(range[side]),
            keyboard: .numbersAndPunctuation,
            label: label,
            identifier: "timeRanges." + (side == 0 ? "start" : "end")
        ) { text in
            guard let minutes = parseClock(text) else { return formatClock(range[side]) }
            act(edited(index: index, side: side, minutes: minutes))
            return formatClock(minutes)
        }
    }

    private func added() -> [[Int]] {
        let start = value.last?.last ?? 0
        return value + [[start, Swift.min(start + Constant.minutesPerHour, Constant.minutesPerDay)]]
    }

    private func edited(index: Int, side: Int, minutes: Int) -> [[Int]] {
        value.enumerated().map { entry in
            guard entry.offset == index else { return entry.element }
            var range = entry.element
            range[side] = minutes
            return range
        }
    }

    private func formatClock(_ minutes: Int) -> String {
        let pad = { (number: Int) in number < 10 ? "0\(number)" : "\(number)" }
        return "\(pad(minutes / Constant.minutesPerHour))\(Constant.clockSeparator)\(pad(minutes % Constant.minutesPerHour))"
    }

    private func parseClock(_ text: String) -> Int? {
        let parts = text.trimmingCharacters(in: .whitespaces).split(separator: Constant.clockSeparator, omittingEmptySubsequences: false)
        guard parts.count == 2,
              Constant.hourDigits.contains(parts[0].count),
              parts[1].count == Constant.minuteDigits,
              parts.allSatisfy({ $0.allSatisfy { $0.isASCII && $0.isNumber } }),
              let hours = Int(parts[0]),
              let minutes = Int(parts[1]),
              minutes < Constant.minutesPerHour
        else { return nil }
        let total = hours * Constant.minutesPerHour + minutes
        return total <= Constant.minutesPerDay ? total : nil
    }
}
