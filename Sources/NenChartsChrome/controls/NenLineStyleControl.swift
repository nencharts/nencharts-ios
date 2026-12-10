import SwiftUI

struct NenLineStyleControl: View {
    let value: String
    let act: (Any) -> Void

    @Environment(\.nenTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    private struct LineStyle {
        let name: String
        let dash: [CGFloat]
    }

    private enum Constant {
        static let length: CGFloat = 32
        static let thickness: CGFloat = 4
        static let strokeWidth: CGFloat = 2
        static let styles = [
            LineStyle(name: "solid", dash: []),
            LineStyle(name: "dashed", dash: [4, 3]),
            LineStyle(name: "dotted", dash: [1, 3]),
        ]
    }

    private var spec: NenSpec { NenSpec(kind: "lineStyle", theme: theme) }

    var body: some View {
        HStack(spacing: spec.style("root").gap) {
            ForEach(Constant.styles, id: \.name) { style in
                Button {
                    act(style.name)
                } label: {
                    line(style)
                }
                .buttonStyle(NenPressStyle(spec: spec, part: "option", selected: style.name == value))
                .accessibilityLabel(style.name)
                .accessibilityAddTraits(style.name == value ? .isSelected : [])
                .nenIdentifier("lineStyle." + style.name)
            }
        }
        .nenIdentifier("lineStyle")
    }

    private func line(_ style: LineStyle) -> some View {
        let stroke = spec.style("line", enabled: isEnabled).stroke ?? Color.primary
        return Path { path in
            path.move(to: CGPoint(x: 0, y: Constant.thickness / 2))
            path.addLine(to: CGPoint(x: Constant.length, y: Constant.thickness / 2))
        }
        .stroke(stroke, style: StrokeStyle(lineWidth: Constant.strokeWidth, dash: style.dash))
        .frame(width: Constant.length, height: Constant.thickness)
    }
}
