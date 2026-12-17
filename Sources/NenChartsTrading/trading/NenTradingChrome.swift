import SwiftUI

/// The chart with the Pro chrome and the Trading pieces: the Strategy panel along the leading edge, with its strategy list, picker, Code, Settings, Results, Monte Carlo and Sweep tabs, the Strategies and Custom entries of the toolbar, the Pine inputs dialog and the script editor above it all. A chart that has the Trading stores should use this in place of `NenChartChrome`; for several charts in a layout use `NenTradingLayoutChrome`.
@MainActor
public struct NenTradingChrome: View {
    private let model: NenChartModel
    private let theme: NenTheme
    private let components: NenComponents
    private let slots: NenSlots
    private let pieces: Set<NenPiece>
    private let tradingPieces: Set<NenTradingPiece>
    private let feeds: [NenFeedEntry]
    private let settings: NenSettingsPersistence?
    private let scripts: NenScriptsPersistence?
    private let hasToolbarEntries: Bool
    @State private var host: NenTradingChartHost?

    /// - Parameters:
    ///   - model: The chart to draw. It must outlive the view.
    ///   - theme: The colour mode and density. The default is dark with the compact density.
    ///   - components: Host views that replace built-in controls and containers.
    ///   - slots: Host views that fill named places in the pieces.
    ///   - pieces: The Pro pieces to show; all of them by default.
    ///   - tradingPieces: The Trading pieces to show; all of them by default.
    ///   - feeds: The datafeeds the symbol picker lists; the symbol button stays disabled while it is empty.
    ///   - settings: Where chart settings and templates are saved; nil keeps them in memory.
    ///   - scripts: Where custom Pine scripts are saved; nil keeps them in memory.
    ///   - hasToolbarEntries: Whether the toolbar lists the Strategies and Custom entries. The default is true.
    public init(
        model: NenChartModel,
        theme: NenTheme = NenTheme(),
        components: NenComponents = NenComponents(),
        slots: NenSlots = NenSlots(),
        pieces: Set<NenPiece> = NenPiece.all,
        tradingPieces: Set<NenTradingPiece> = NenTradingPiece.all,
        feeds: [NenFeedEntry] = [],
        settings: NenSettingsPersistence? = nil,
        scripts: NenScriptsPersistence? = nil,
        hasToolbarEntries: Bool = true
    ) {
        self.model = model
        self.theme = theme
        self.components = components
        self.slots = slots
        self.pieces = pieces
        self.tradingPieces = tradingPieces
        self.feeds = feeds
        self.settings = settings
        self.scripts = scripts
        self.hasToolbarEntries = hasToolbarEntries
    }

    public var body: some View {
        ZStack {
            NenChartChrome(
                model: model, theme: theme, components: components, slots: slots,
                pieces: pieces, feeds: feeds, settings: settings
            )
            NenTradingOverlayView(chart: model, pieces: tradingPieces, chromePieces: pieces)
        }
        .environment(\.nenTheme, theme)
        .nenComponents(components)
        .nenSlots(slots)
        .onAppear(perform: startHost)
        .onDisappear {
            host?.stop()
            host = nil
        }
    }

    private func startHost() {
        guard host == nil else { return }
        let started = NenTradingChartHost(
            chart: model, scripts: scripts ?? NenMemoryScripts(), hasToolbarEntries: hasToolbarEntries
        )
        started.start()
        host = started
    }
}
