import SwiftUI

/// Draws the cells of the layout side by side or one above the other, with a draggable divider between them, the Layout menu and, on a phone, the switcher that picks the active cell. Pressing a cell makes it the active one.
@MainActor
public struct NenSplitView<Cell: View>: View {
    @ObservedObject private var host: NenTradingHost
    private let cell: (NenCellView) -> Cell
    @Environment(\.nenTheme) private var theme

    /// - Parameters:
    ///   - host: The layout to draw.
    ///   - cell: Draws the content of a cell once the cell has grown into its rectangle; it should show the cell's chart, which `host.chart(forCell:)` returns.
    public init(host: NenTradingHost, @ViewBuilder cell: @escaping (NenCellView) -> Cell) {
        self.host = host
        self.cell = cell
    }

    public var body: some View {
        if let layout = host.layout {
            GeometryReader { proxy in
                ZStack(alignment: .topLeading) {
                    ForEach(layout.cells.filter(\.visible), id: \.id) { model in
                        NenSplitCell(cell: model, layout: layout, act: host.act, content: Group { if model.grown { cell(model) } })
                            .frame(width: CGFloat(model.rect.width) * proxy.size.width, height: CGFloat(model.rect.height) * proxy.size.height)
                            .offset(x: CGFloat(model.rect.left) * proxy.size.width, y: CGFloat(model.rect.top) * proxy.size.height)
                            .zIndex(model.active ? 1 : 0)
                    }
                    ForEach(layout.dividers, id: \.path) { divider in
                        NenSplitDivider(divider: divider, viewSize: proxy.size) { path, ratio in
                            host.act(.moveDivider(path: path, ratio: ratio))
                        }
                        .zIndex(2)
                    }
                    switcher(layout)
                    menu(layout)
                    NenSlotView(name: NenTradingSlotName.splitViewOverlay)
                }
                .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
                .onAppear { host.act(.setViewWidth(height: Double(proxy.size.height), width: Double(proxy.size.width))) }
                .onChange(of: proxy.size) { size in
                    host.act(.setViewWidth(height: Double(size.height), width: Double(size.width)))
                }
            }
            .accessibilityElement(children: .contain)
            .nenIdentifier("splitView")
        }
    }

    @ViewBuilder
    private func switcher(_ layout: NenLayoutModel) -> some View {
        if !layout.switcher.isEmpty {
            HStack(spacing: theme.size(NenTokenName.gapSmall)) {
                ForEach(layout.switcher, id: \.id) { item in
                    NenButton(model: NenButtons.model(of: item, variant: .secondary), act: { value in
                        if let id = value as? String {
                            host.act(.activateCell(cellId: id))
                        }
                    })
                }
            }
            .padding(theme.size(NenTokenName.gapSmall))
            .background(theme.color(NenTokenName.backgroundSurface))
            .clipShape(RoundedRectangle(cornerRadius: theme.size(NenTokenName.radiusBase)))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .padding(theme.size(NenTokenName.gapBase))
            .zIndex(2)
        }
    }

    @ViewBuilder
    private func menu(_ layout: NenLayoutModel) -> some View {
        if let menu = layout.menu {
            NenAnchoredMenu(menu: menu, act: { value in
                if let id = value as? String {
                    host.act(.choose(id: id))
                } else {
                    host.act(.setMenuOpen(anchor: nil, open: false))
                }
            })
            .zIndex(3)
        }
    }
}
