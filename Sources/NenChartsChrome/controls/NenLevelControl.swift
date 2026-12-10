import SwiftUI

struct NenLevelControl: View {
    let color: String
    let value: Double
    let visible: Bool
    let act: (Any) -> Void

    @Environment(\.nenTheme) private var theme

    private var row: NenResolvedStyle { NenStyle.resolve(kind: "level", part: "row", theme: theme) }

    var body: some View {
        HStack(spacing: row.gap) {
            NenSwitchControl(value: visible) { send(visible: $0 as? Bool) }
            NenNumberControl(max: nil, min: nil, nullable: false, placeholder: nil, step: nil, value: value) {
                send(value: $0 as? Double)
            }
            NenColorControl(placeholder: nil, value: color) { send(color: $0 as? String) }
        }
        .frame(height: row.height)
        .nenIdentifier("level")
    }

    private func send(visible: Bool? = nil, value: Double? = nil, color: String? = nil) {
        act(["visible": visible ?? self.visible, "value": value ?? self.value, "color": color ?? self.color] as [String: Any])
    }
}
