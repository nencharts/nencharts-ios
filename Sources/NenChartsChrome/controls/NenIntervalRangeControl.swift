import SwiftUI

struct NenIntervalRangeControl: View {
    let from: Double
    let max: Double?
    let min: Double?
    let to: Double
    let visible: Bool
    let act: (Any) -> Void

    @Environment(\.nenTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    private enum Constant {
        static let separator = "-"
    }

    private var spec: NenSpec { NenSpec(kind: "intervalRange", theme: theme) }

    var body: some View {
        HStack(spacing: spec.style("row").gap) {
            NenSwitchControl(value: visible) { send(visible: $0 as? Bool) }
            NenNumberControl(max: max, min: min, nullable: false, placeholder: nil, step: nil, value: from) {
                send(from: $0 as? Double)
            }
            Text(Constant.separator).nenSurface(spec.style("separator", enabled: isEnabled))
            NenNumberControl(max: max, min: min, nullable: false, placeholder: nil, step: nil, value: to) {
                send(to: $0 as? Double)
            }
        }
        .nenIdentifier("intervalRange")
    }

    private func send(visible: Bool? = nil, from: Double? = nil, to: Double? = nil) {
        act(["visible": visible ?? self.visible, "from": from ?? self.from, "to": to ?? self.to] as [String: Any])
    }
}
