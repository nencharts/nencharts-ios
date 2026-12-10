import SwiftUI

private enum DividerMetric {
    static let minRatio = 0.1
    static let maxRatio = 0.9
}

struct NenSplitDivider: View {
    let divider: NenDividerView
    let viewSize: CGSize
    let move: ([NenDividerStep], Double) -> Void
    @State private var startRatio: Double?
    @Environment(\.nenTheme) private var theme

    private var isHorizontal: Bool { divider.orientation == .horizontal }
    private var extent: CGFloat {
        isHorizontal ? CGFloat(divider.parent.width) * viewSize.width : CGFloat(divider.parent.height) * viewSize.height
    }
    private var hitWidth: CGFloat { theme.size(NenTradingTokenName.gapLarge) }

    var body: some View {
        let length = isHorizontal ? CGFloat(divider.parent.height) * viewSize.height : CGFloat(divider.parent.width) * viewSize.width
        let position = isHorizontal
            ? CGPoint(x: CGFloat(divider.parent.left + divider.parent.width * divider.ratio) * viewSize.width,
                      y: (CGFloat(divider.parent.top) * viewSize.height) + length / 2)
            : CGPoint(x: (CGFloat(divider.parent.left) * viewSize.width) + length / 2,
                      y: CGFloat(divider.parent.top + divider.parent.height * divider.ratio) * viewSize.height)
        Color.clear
            .frame(width: isHorizontal ? hitWidth : length, height: isHorizontal ? length : hitWidth)
            .overlay(
                theme.color(NenTokenName.border)
                    .frame(
                        width: isHorizontal ? theme.size(NenTokenName.borderWidth) : nil,
                        height: isHorizontal ? nil : theme.size(NenTokenName.borderWidth)
                    )
            )
            .contentShape(Rectangle())
            .gesture(drag)
            .accessibilityElement()
            .accessibilityAddTraits(.isButton)
            .accessibilityValue(Text("\(Int((divider.ratio * NenSplitDivider.percent).rounded()))%"))
            .nenIdentifier("splitView.divider")
            .position(position)
    }

    private static let percent = 100.0

    private var drag: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .onChanged { value in
                let start = startRatio ?? divider.ratio
                startRatio = start
                guard extent > 0 else { return }
                let travelled = isHorizontal ? value.translation.width : value.translation.height
                let ratio = start + Double(travelled / extent)
                move(divider.path, min(DividerMetric.maxRatio, max(DividerMetric.minRatio, ratio)))
            }
            .onEnded { _ in startRatio = nil }
    }
}
