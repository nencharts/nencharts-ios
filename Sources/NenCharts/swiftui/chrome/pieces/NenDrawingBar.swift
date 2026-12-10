import SwiftUI

private enum DrawingBarText {
    static let endSlot = "drawingBar.end"
    static let magnetId = "magnet"
    static let barFrame = "drawingBar.bar"
    static let groupFramePrefix = "drawingBar.group."
    static let kind = "drawingBar"
    static let itemPart = "item"
    static let expanderPart = "expander"
    static let expanderIconPart = "expanderIcon"
}

extension NenButtonCell {
    static func drawingBarItem(theme: NenTheme) -> NenButtonCell {
        let item = NenSpec(kind: DrawingBarText.kind, theme: theme).style(DrawingBarText.itemPart)
        return NenButtonCell(width: item.width, height: item.height, iconWidth: nil)
    }
}

/// The bar of drawing tools beside the chart, with the flyout of the open tool group.
@MainActor
public struct NenDrawingBar: View {
    private let chart: NenChartModel

    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenDrawingBarAction.kind) { (model: NenDrawingBarModel, store) in
            NenDrawingBarContent(model: model, store: store)
        }
    }
}

@MainActor
private struct NenDrawingBarContent: View {
    let model: NenDrawingBarModel
    let store: NenChromeStore<NenDrawingBarModel>
    @State private var frames: [String: CGRect] = [:]
    @Environment(\.nenTheme) private var theme

    private var spec: NenSpec { NenSpec(kind: DrawingBarText.kind, theme: theme) }

    private var itemCell: NenButtonCell { NenButtonCell.drawingBarItem(theme: theme) }

    private var expanderCell: NenButtonCell {
        let expander = spec.style(DrawingBarText.expanderPart)
        return NenButtonCell(width: expander.width, height: expander.height, iconWidth: spec.style(DrawingBarText.expanderIconPart).width)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            if model.visible {
                bar
            } else {
                NenButton(model: model.expandRail, cell: itemCell, act: { _ in press(model.expandRail.id) })
            }
            flyout
        }
        .onPreferenceChange(NenFrameKey.self) { frames = $0 }
    }

    private var bar: some View {
        VStack(spacing: theme.size(NenTokenName.drawingBarGap)) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: theme.size(NenTokenName.drawingBarGap)) {
                    ForEach(model.items, id: \.id) { item in
                        itemView(item)
                    }
                }
            }
            NenButton(model: model.collapse, cell: itemCell, act: { _ in press(model.collapse.id) })
            NenSlotView(name: DrawingBarText.endSlot)
        }
        .padding(.vertical, theme.size(NenTokenName.drawingBarPaddingY))
        .frame(width: theme.size(NenTokenName.drawingBarWidth))
        .frame(maxHeight: .infinity)
        .foregroundColor(theme.color(NenTokenName.objectIcon))
        .background(theme.color(NenTokenName.backgroundSurface))
        .overlay(alignment: .trailing) {
            theme.color(NenTokenName.border).frame(width: theme.size(NenTokenName.borderWidth))
        }
        .nenReportFrame(DrawingBarText.barFrame)
    }

    @ViewBuilder
    private func itemView(_ item: NenItem) -> some View {
        switch item.kind {
        case .divider:
            theme.color(NenTokenName.border)
                .frame(width: theme.size(NenTokenName.drawingBarDividerWidth), height: theme.size(NenTokenName.borderWidth))
                .padding(.vertical, theme.size(NenTokenName.gapSmall))
        case .menu:
            ZStack(alignment: .trailing) {
                itemButton(item)
                NenButton(model: expandModel(for: item.id), cell: expanderCell, act: { _ in
                    store.send(NenDrawingBarAction.toggleGroup(id: item.id))
                })
            }
            .nenReportFrame(DrawingBarText.groupFramePrefix + item.id)
        default:
            itemButton(item)
        }
    }

    private func itemButton(_ item: NenItem) -> some View {
        NenButton(model: NenButtons.model(of: item, variant: NenButtons.iconOrText(item)), cell: NenButtons.iconOrText(item) == .icon ? itemCell : nil, act: { _ in press(item.id) })
    }

    private func expandModel(for id: String) -> NenButtonModel {
        let expand = model.expand
        return NenButtonModel(
            busy: expand.busy,
            icon: expand.icon,
            id: expand.id,
            label: expand.label,
            state: NenItemState(active: model.flyout?.menu.id == id, disabled: expand.state.disabled),
            variant: expand.variant
        )
    }

    @ViewBuilder
    private var flyout: some View {
        if let menu = model.flyout?.menu {
            NenMenu(model: anchored(menu), act: { value in
                if let choice = value as? String {
                    choose(choice, in: menu.id)
                } else {
                    store.send(NenDrawingBarAction.closeGroup(id: menu.id))
                }
            })
        }
    }

    private func anchored(_ menu: NenMenuModel) -> NenMenuModel {
        let bar = frames[DrawingBarText.barFrame]
        let group = frames[DrawingBarText.groupFramePrefix + menu.id]
        let anchor = bar.flatMap { bar in
            group.map { CGRect(x: bar.minX, y: $0.minY, width: bar.width, height: $0.height).nenAnchor }
        }
        return NenMenuModel(anchor: anchor, id: menu.id, items: menu.items, open: menu.open, placement: menu.placement ?? .right)
    }

    private func choose(_ choice: String, in group: String) {
        if group == DrawingBarText.magnetId, let mode = NenOverlayMode(rawValue: choice) {
            store.send(NenDrawingBarAction.setMagnetMode(mode: mode))
        } else {
            store.send(NenDrawingBarAction.pickTool(group: group, tool: choice))
        }
    }

    private func press(_ id: String) {
        store.send(NenDrawingBarAction.press(id: id))
    }
}
