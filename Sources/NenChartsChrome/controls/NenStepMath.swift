import Foundation

enum NenNumberText {
    private static let integerLimit = 1e15

    static func text(_ value: Double) -> String {
        value == value.rounded() && abs(value) < integerLimit ? String(Int64(value)) : String(value)
    }

    static func decimals(_ value: Double) -> Int {
        let parts = text(value).split(separator: ".", omittingEmptySubsequences: false)
        return parts.count > 1 ? parts[1].count : 0
    }
}

enum NenStepMath {
    private static let decimalBase = 10.0

    static func clamp(_ value: Double, min: Double?, max: Double?) -> Double {
        let above = min.map { Swift.max($0, value) } ?? value
        return max.map { Swift.min($0, above) } ?? above
    }

    static func snapToStep(_ value: Double, origin: Double, step: Double) -> Double {
        fixDecimals(((value - origin) / step).rounded() * step + origin, sources: [step, origin])
    }

    static func stepBy(_ value: Double, _ delta: Double) -> Double {
        fixDecimals(value + delta, sources: [value, delta])
    }

    private static func fixDecimals(_ value: Double, sources: [Double]) -> Double {
        let scale = pow(decimalBase, Double(sources.map(NenNumberText.decimals).max() ?? 0))
        return (value * scale).rounded() / scale
    }
}
