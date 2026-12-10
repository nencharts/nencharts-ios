import SwiftUI

private enum DrawingToolbarText {
    static let endSlot = "drawingToolbar.end"
    static let entryFramePrefix = "drawingToolbar.entry."
    static let areaFrame = "drawingToolbar.area"
    static let blurToRadius: CGFloat = 0.5
}

/// The floating toolbar of the selected drawing, with its drag handle, colour popovers and menus.
@MainActor
public struct NenDrawingToolbar: View {
    private let chart: NenChartModel

    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenDrawingToolbarAction.kind) { (model: NenDrawingToolbarModel, store) in
            NenDrawingToolbarContent(model: model, store: store)
        }
    }
}

@MainActor
private struct NenDrawingToolbarContent: View {
    let model: NenDrawingToolbarModel
    let store: NenChromeStore<NenDrawingToolbarModel>
    @State private var grab: NenOffset?
    @State private var frames: [String: CGRect] = [:]
    @Environment(\.nenTheme) private var theme

    var body: some View {
        ZStack(alignment: .topLeading) {
            if model.shown {
                bar
                    .fixedSize()
                    .frame(width: .zero, height: .zero, alignment: .bottom)
                    .offset(x: model.centerX + model.offset.x, y: model.bottomY + model.offset.y)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .overlay(alignment: .topLeading) {
            ForEach(model.items, id: \.id) { item in
                if let menu = model.menus.first(where: { $0.id == item.id }) {
                    NenMenu(model: anchored(menu, item: item), act: { value in
                        if let id = value as? String {
                            store.send(NenDrawingToolbarAction.choose(id: id))
                        } else {
                            store.send(NenDrawingToolbarAction.close(id: item.id))
                        }
                    })
                }
                if let color = model.colors.first(where: { $0.id == item.id }) {
                    colorPopover(color, item: item)
                }
            }
        }
        .nenReportFrame(DrawingToolbarText.areaFrame)
        .onPreferenceChange(NenFrameKey.self) { frames = $0 }
    }

    private func anchor(of item: NenItem) -> NenAnchorRect? {
        guard let entry = frames[DrawingToolbarText.entryFramePrefix + item.id], let area = frames[DrawingToolbarText.areaFrame] else { return nil }
        return entry.offsetBy(dx: -area.minX, dy: -area.minY).nenAnchor
    }

    private func anchored(_ menu: NenMenuModel, item: NenItem) -> NenMenuModel {
        guard menu.open else { return menu }
        return NenMenuModel(anchor: menu.anchor ?? anchor(of: item), id: menu.id, items: menu.items, open: true, placement: menu.placement ?? .below)
    }

    private func colorPopover(_ color: NenColorButtonModel, item: NenItem) -> some View {
        let popover = color.popover
        let shown = popover.open
            ? NenPopoverModel(anchor: popover.anchor ?? anchor(of: item), id: popover.id, open: true, placement: popover.placement ?? .below)
            : popover
        return NenPopover(model: shown, act: { _ in store.send(NenDrawingToolbarAction.close(id: item.id)) }) {
            VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapSmall)) {
                Text(color.row.label)
                    .font(.system(size: theme.size(NenTokenName.fontSizeBase)))
                    .foregroundColor(theme.color(NenTokenName.objectSecondary))
                NenControlView(control: color.row.control, act: { value in
                    store.send(NenDrawingToolbarAction.setColor(id: item.id, value: (value as? String) ?? ""))
                })
                .disabled(color.row.disabled)
            }
        }
    }

    private var bar: some View {
        HStack(spacing: theme.size(NenTokenName.toolbarGap)) {
            handle
            ForEach(model.items, id: \.id) { item in
                NenDrawingToolbarEntry(
                    item: item,
                    color: model.colors.first { $0.id == item.id },
                    store: store
                )
            }
            NenSlotView(name: DrawingToolbarText.endSlot)
        }
        .padding(theme.size(NenTokenName.gapSmall))
        .background(theme.color(NenTokenName.backgroundSurface))
        .clipShape(RoundedRectangle(cornerRadius: theme.size(NenTokenName.radiusBase)))
        .overlay(
            RoundedRectangle(cornerRadius: theme.size(NenTokenName.radiusBase))
                .stroke(theme.color(NenTokenName.border), lineWidth: theme.size(NenTokenName.borderWidth))
        )
        .shadow(
            color: theme.color(NenTokenName.shadow),
            radius: theme.size(NenTokenName.shadowBlur) * DrawingToolbarText.blurToRadius,
            x: 0,
            y: theme.size(NenTokenName.shadowOffsetY)
        )
        .fixedSize()
    }

    private var handle: some View {
        NenIcon(model.handle.icon ?? "", size: theme.size(NenTokenName.iconSize))
            .foregroundColor(theme.color(NenTokenName.objectIcon))
            .frame(width: theme.size(NenTokenName.controlHeightSmall), height: theme.size(NenTokenName.drawingBarButtonHeight))
            .contentShape(Rectangle())
            .accessibilityLabel(model.handle.label)
            .gesture(
                DragGesture(coordinateSpace: .global)
                    .onChanged { drag in
                        let start = grab ?? model.offset
                        grab = start
                        store.send(NenDrawingToolbarAction.setOffset(offset: NenOffset(x: start.x + drag.translation.width, y: start.y + drag.translation.height)))
                    }
                    .onEnded { _ in grab = nil }
            )
    }
}

@MainActor
private struct NenDrawingToolbarEntry: View {
    let item: NenItem
    let color: NenColorButtonModel?
    let store: NenChromeStore<NenDrawingToolbarModel>
    @Environment(\.nenTheme) private var theme

    private var frameId: String { DrawingToolbarText.entryFramePrefix + item.id }

    var body: some View {
        ZStack(alignment: .bottom) {
            NenButton(model: NenButtons.model(of: item, variant: .icon), cell: NenButtonCell.drawingBarItem(theme: theme), act: { _ in
                if item.kind == .button {
                    store.send(NenDrawingToolbarAction.press(id: item.id))
                } else {
                    store.send(NenDrawingToolbarAction.toggle(id: item.id))
                }
            })
            .overlay(alignment: .bottom) {
                if let color {
                    (NenCssColor.parse(color.swatch) ?? .clear)
                        .frame(height: theme.size(NenTokenName.gapSmall))
                        .clipShape(RoundedRectangle(cornerRadius: theme.size(NenTokenName.radiusSmall)))
                        .padding(.horizontal, theme.size(NenTokenName.paddingX))
                        .padding(.bottom, theme.size(NenTokenName.gapSmall))
                        .allowsHitTesting(false)
                }
            }
        }
        .nenReportFrame(frameId)
    }
}
