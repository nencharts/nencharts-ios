import SwiftUI

/// The charts of a layout, each with the Pro chrome, split as the layout says, with the Trading pieces above them acting on the active cell's chart.
@MainActor
public struct NenTradingLayoutChrome: View {
    @ObservedObject private var host: NenTradingHost
    private let theme: NenTheme
    private let components: NenComponents
    private let slots: NenSlots
    private let pieces: Set<NenPiece>
    private let tradingPieces: Set<NenTradingPiece>
    private let feeds: [NenFeedEntry]
    private let settings: NenSettingsPersistence?

    /// - Parameters:
    ///   - host: The layout to draw. It must outlive the view.
    ///   - theme: The colour mode and density. The default is dark with the compact density.
    ///   - components: Host views that replace built-in controls and containers.
    ///   - slots: Host views that fill named places in the pieces.
    ///   - pieces: The Pro pieces each cell shows; all of them by default.
    ///   - tradingPieces: The Trading pieces to show; all of them by default. Without `splitView` only the active cell shows.
    ///   - feeds: The datafeeds the symbol picker lists; the symbol button stays disabled while it is empty.
    ///   - settings: Where chart settings and templates are saved; nil keeps them in memory.
    public init(
        host: NenTradingHost,
        theme: NenTheme = NenTheme(),
        components: NenComponents = NenComponents(),
        slots: NenSlots = NenSlots(),
        pieces: Set<NenPiece> = NenPiece.all,
        tradingPieces: Set<NenTradingPiece> = NenTradingPiece.all,
        feeds: [NenFeedEntry] = [],
        settings: NenSettingsPersistence? = nil
    ) {
        self.host = host
        self.theme = theme
        self.components = components
        self.slots = slots
        self.pieces = pieces
        self.tradingPieces = tradingPieces
        self.feeds = feeds
        self.settings = settings
    }

    public var body: some View {
        ZStack {
            if let chart = host.activeChart {
                NenChartChrome(
                    model: chart, theme: theme, components: components, slots: slots,
                    pieces: pieces, feeds: feeds, settings: settings,
                    content: { AnyView(cells) }
                )
                NenTradingOverlayView(chart: chart, pieces: tradingPieces, chromePieces: pieces)
                    .id(host.layout?.activeCellId)
            }
        }
        .environment(\.nenTheme, theme)
        .nenComponents(components)
        .nenSlots(slots)
        .task { host.start() }
        .onDisappear { host.stop() }
    }

    @ViewBuilder
    private var cells: some View {
        if tradingPieces.contains(.splitView) {
            NenSplitView(host: host) { cell in
                chrome(of: cell)
            }
        } else if let active = host.layout?.cells.first(where: { $0.active }) {
            chrome(of: active)
        }
    }

    @ViewBuilder
    private func chrome(of cell: NenCellView) -> some View {
        if let chart = host.chart(forCell: cell.id) {
            NenChartArea(model: chart, pieces: pieces, reportsFrame: cell.active)
        }
    }
}
