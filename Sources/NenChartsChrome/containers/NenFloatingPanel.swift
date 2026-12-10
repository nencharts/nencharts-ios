import SwiftUI

enum NenPanelPlacement {
    private static let anchorGap: CGFloat = 1

    static func position(anchor: NenAnchorRect?, placement: NenMenuPlacement, panel: CGSize, viewport: CGSize) -> CGPoint {
        let rect = anchor ?? NenAnchorRect(height: 0, width: 0, x: 0, y: 0)
        let left = placement == .right ? rect.x + rect.width + Double(anchorGap) : rect.x
        let top = placement == .right ? rect.y : rect.y + rect.height + Double(anchorGap)
        let canFlip = rect.width == 0 && rect.height == 0
        return CGPoint(
            x: placeAlong(left, panel: Double(panel.width), viewport: Double(viewport.width), canFlip: canFlip),
            y: placeAlong(top, panel: Double(panel.height), viewport: Double(viewport.height), canFlip: canFlip)
        )
    }

    static func availableHeight(anchor: NenAnchorRect?, placement: NenMenuPlacement, viewport: CGSize) -> CGFloat {
        let rect = anchor ?? NenAnchorRect(height: 0, width: 0, x: 0, y: 0)
        let top = placement == .right ? rect.y : rect.y + rect.height + Double(anchorGap)
        return CGFloat(Swift.max(0, Double(viewport.height) - top))
    }

    private static func placeAlong(_ start: Double, panel: Double, viewport: Double, canFlip: Bool) -> CGFloat {
        let flipped = canFlip && start + panel > viewport ? start - panel : start
        return CGFloat(Swift.max(0, Swift.min(flipped, viewport - panel)))
    }
}

private struct NenPanelSizeKey: PreferenceKey {
    static let defaultValue = CGSize.zero

    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}

private struct NenPanelMaxHeightKey: EnvironmentKey {
    static let defaultValue = CGFloat.infinity
}

extension EnvironmentValues {
    var nenPanelMaxHeight: CGFloat {
        get { self[NenPanelMaxHeightKey.self] }
        set { self[NenPanelMaxHeightKey.self] = newValue }
    }
}

struct NenFloatingPanel<Content: View>: View {
    let anchor: NenAnchorRect?
    let placement: NenMenuPlacement?
    let dismiss: () -> Void
    let content: Content

    @State private var panelSize = CGSize.zero

    init(anchor: NenAnchorRect?, placement: NenMenuPlacement?, dismiss: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.anchor = anchor
        self.placement = placement
        self.dismiss = dismiss
        self.content = content()
    }

    var body: some View {
        GeometryReader { viewport in
            let origin = NenPanelPlacement.position(
                anchor: anchor,
                placement: placement ?? .below,
                panel: panelSize,
                viewport: viewport.size
            )
            ZStack(alignment: .topLeading) {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture(perform: dismiss)
                content
                    .environment(
                        \.nenPanelMaxHeight,
                        NenPanelPlacement.availableHeight(anchor: anchor, placement: placement ?? .below, viewport: viewport.size)
                    )
                    .fixedSize()
                    .background(
                        GeometryReader { panel in
                            Color.clear.preference(key: NenPanelSizeKey.self, value: panel.size)
                        }
                    )
                    .offset(x: origin.x, y: origin.y)
            }
        }
        .onPreferenceChange(NenPanelSizeKey.self) { panelSize = $0 }
    }
}
