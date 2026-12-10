import SwiftUI

private enum ToolbarSlot {
    static let start = "toolbar.start"
    static let end = "toolbar.end"
}

/// The chart toolbar: symbol, timeframes, menus and the items the host added.
@MainActor
public struct NenToolbar: View {
    private let chart: NenChartModel

    /// - Parameters:
    ///   - chart: The chart that owns the store.
    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenToolbarAction.kind) { (model: NenToolbarModel, store) in
            NenToolbarContent(chart: chart, model: model, store: store)
        }
    }
}

@MainActor
private struct NenToolbarContent: View {
    let model: NenToolbarModel
    let store: NenChromeStore<NenToolbarModel>
    @StateObject private var picker: NenChromeStore<NenSymbolPickerModel>
    @State private var frames: [String: CGRect] = [:]
    @Environment(\.nenTheme) private var theme

    init(chart: NenChartModel, model: NenToolbarModel, store: NenChromeStore<NenToolbarModel>) {
        self.model = model
        self.store = store
        _picker = StateObject(wrappedValue: NenChromeStore<NenSymbolPickerModel>(chart: chart, kind: NenSymbolPickerAction.kind.rawValue))
    }

    var body: some View {
        HStack(spacing: theme.size(NenTokenName.toolbarGap)) {
            NenSlotView(name: ToolbarSlot.start)
            GeometryReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: theme.size(NenTokenName.toolbarGap)) {
                        ForEach(model.items, id: \.item.id) { entry in
                            entryView(entry)
                        }
                    }
                    .frame(minWidth: proxy.size.width, alignment: .leading)
                }
            }
            NenSlotView(name: ToolbarSlot.end)
        }
        .padding(.horizontal, theme.size(NenTokenName.toolbarPaddingX))
        .frame(height: theme.size(NenTokenName.toolbarHeight))
        .font(.system(size: theme.size(NenTokenName.toolbarFontSize)))
        .foregroundColor(theme.color(NenTokenName.objectPrimary))
        .background(theme.color(NenTokenName.backgroundSurface))
        .overlay(alignment: .bottom) {
            theme.color(NenTokenName.border).frame(height: theme.size(NenTokenName.borderWidth))
        }
        .onPreferenceChange(NenFrameKey.self) { frames = $0 }
    }

    @ViewBuilder
    private func entryView(_ entry: NenToolbarEntry) -> some View {
        switch entry.item.kind {
        case .chips:
            HStack(spacing: theme.size(NenTokenName.toolbarGap)) {
                ForEach(entry.chips, id: \.id) { chip in
                    NenButton(model: NenButtons.model(of: chip, variant: .secondary), cell: nil, look: theme.toolbarLook(.chip), act: { _ in
                        store.send(NenToolbarAction.pick(id: chip.id))
                    })
                }
            }
        case .menu:
            menuEntry(entry)
        case .divider:
            theme.color(NenTokenName.border)
                .frame(width: theme.size(NenTokenName.borderWidth), height: theme.size(NenTokenName.toolbarSeparatorHeight))
                .padding(.horizontal, theme.size(NenTokenName.gapSmall))
        case .spacer:
            Spacer(minLength: 0)
        case .button, .symbol:
            buttonEntry(entry)
        }
    }

    private func buttonEntry(_ entry: NenToolbarEntry) -> some View {
        let item = entry.item
        let isSymbol = item.kind == .symbol
        let variant: NenButtonVariant = !isSymbol && entry.iconOnly && item.icon != nil ? .icon : .secondary
        return NenButton(model: NenButtons.model(of: item, variant: variant), cell: nil, look: theme.toolbarLook(isSymbol ? .symbol : .item, hasChevron: entry.opensMenu && !entry.iconOnly), act: { _ in
            if isSymbol {
                picker.send(NenSymbolPickerAction.setOpen(open: !(picker.model?.open ?? false)))
            } else {
                store.send(NenToolbarAction.press(anchor: frames[item.id]?.nenAnchor, id: item.id))
            }
        })
        .nenReportFrame(item.id)
    }

    private func menuEntry(_ entry: NenToolbarEntry) -> some View {
        let item = entry.item
        return NenButton(
            model: NenButtons.model(of: item, variant: entry.iconOnly ? .icon : .secondary),
            cell: nil,
            look: theme.toolbarLook(.item, hasChevron: !entry.iconOnly),
            act: { _ in
                store.send(NenToolbarAction.toggleMenu(id: entry.menu?.id ?? item.id))
            }
        )
        .nenReportFrame(item.id)
    }
}

/// The menus of the toolbar, drawn over the whole chrome so the toolbar's own height and scrolling never clip them.
@MainActor
struct NenToolbarMenus: View {
    let chart: NenChartModel
    let frames: [String: CGRect]

    var body: some View {
        NenStoreView(chart: chart, kind: NenToolbarAction.kind) { (model: NenToolbarModel, store) in
            ForEach(model.items.filter { $0.item.kind == .menu }, id: \.item.id) { entry in
                menu(of: entry, store: store)
            }
        }
    }

    @ViewBuilder
    private func menu(of entry: NenToolbarEntry, store: NenChromeStore<NenToolbarModel>) -> some View {
        if let shown = entry.menu, shown.open {
            NenMenu(
                model: NenMenuModel(
                    anchor: frames[entry.item.id]?.nenAnchor,
                    id: shown.id,
                    items: shown.items,
                    open: true,
                    placement: shown.placement ?? .below
                ),
                act: { value in
                    if let id = value as? String {
                        store.send(NenToolbarAction.pick(id: id))
                    } else {
                        store.send(NenToolbarAction.closeMenu(id: shown.id))
                    }
                }
            )
        }
    }
}
