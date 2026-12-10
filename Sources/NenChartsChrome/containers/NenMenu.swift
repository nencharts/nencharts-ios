import SwiftUI

/// Draws a menu for `model` and sends the id of the chosen item to `act`, or `false` when the menu is dismissed.
///
/// The anchor of the model is in the coordinate space of the area the menu fills.
public struct NenMenu: View {
    public let model: Any
    public let act: (Any) -> Void

    public init(model: Any, act: @escaping (Any) -> Void) {
        self.model = model
        self.act = act
    }

    public init(model: NenMenuModel, act: @escaping (Any) -> Void) {
        self.model = model
        self.act = act
    }

    public var body: some View {
        if let menu = model as? NenMenuModel {
            NenOverridable(\.menu, model: menu, act: act) {
                NenMenuContent(model: menu, act: act)
            }
        }
    }
}

private struct NenMenuContent: View {
    let model: NenMenuModel
    let act: (Any) -> Void

    @Environment(\.nenTheme) private var theme
    @Environment(\.nenPanelMaxHeight) private var availableHeight

    private enum Constant {
        static let visibleItems: CGFloat = 10
        static let gapDivisor: CGFloat = 2
        static let dismiss = false
    }

    private var spec: NenSpec { NenSpec(kind: "menu", theme: theme) }

    var body: some View {
        if model.open {
            NenFloatingPanel(anchor: model.anchor, placement: model.placement, dismiss: { act(Constant.dismiss) }) {
                panel
            }
        }
    }

    private var panel: some View {
        let container = spec.style("container")
        return ScrollView {
            VStack(spacing: spec.size("gap-small") / Constant.gapDivisor) {
                ForEach(model.items, id: \.id) { item in
                    NenMenuItemRow(item: item) { act($0) }
                }
            }
        }
        .frame(maxHeight: min(spec.size("menu-item-height") * Constant.visibleItems, availableHeight - container.padding.top - container.padding.bottom))
        .fixedSize(horizontal: false, vertical: true)
        .frame(minWidth: spec.size("menu-min-width"))
        .nenSurface(container)
        .nenIdentifier("menu")
    }
}

private struct NenMenuItemRow: View {
    let item: NenItem
    let choose: (String) -> Void

    @Environment(\.nenTheme) private var theme

    private var spec: NenSpec { NenSpec(kind: "menu", theme: theme) }

    var body: some View {
        if item.kind == .divider {
            separator
        } else {
            Button {
                if !item.state.disabled { choose(item.id) }
            } label: {
                HStack(spacing: spec.style("item").gap) {
                    if let icon = item.icon {
                        NenIcon(icon, size: spec.size("icon-size"))
                    }
                    Text(item.label)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if item.state.active && item.kind != .menu {
                        NenCheckmark(size: spec.size("icon-size"), thickness: spec.size("chevron-stroke"))
                    }
                }
            }
            .buttonStyle(NenPressStyle(spec: spec, part: "item", selected: item.state.active))
            .disabled(item.state.disabled)
            .accessibilityAddTraits(item.state.active ? .isSelected : [])
            .nenIdentifier("menu.item." + item.id)
        }
    }

    @ViewBuilder
    private var separator: some View {
        if item.label.isEmpty {
            Color.clear.nenSurface(spec.style("divider"))
        } else {
            let heading = NenSpec(kind: "table", theme: theme).style("header")
            Text(item.label)
                .textCase(.uppercase)
                .font(heading.fontSize.map { Font.system(size: $0, weight: .semibold) })
                .foregroundColor(heading.foreground)
                .padding(.top, spec.size("gap-base"))
                .padding(.bottom, spec.size("gap-small"))
                .padding(.horizontal, spec.size("padding-x"))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct NenCheckmark: View {
    let size: CGFloat
    let thickness: CGFloat

    private enum Constant {
        static let start = CGPoint(x: 0.2, y: 0.55)
        static let corner = CGPoint(x: 0.42, y: 0.78)
        static let end = CGPoint(x: 0.8, y: 0.25)
    }

    var body: some View {
        Path { path in
            path.move(to: scaled(Constant.start))
            path.addLine(to: scaled(Constant.corner))
            path.addLine(to: scaled(Constant.end))
        }
        .stroke(style: StrokeStyle(lineWidth: thickness, lineCap: .round, lineJoin: .round))
        .frame(width: size, height: size)
    }

    private func scaled(_ point: CGPoint) -> CGPoint {
        CGPoint(x: point.x * size, y: point.y * size)
    }
}
