import SwiftUI

/// The chart with the Pro chrome around it: the toolbar on top, the drawing bar at the side, the chart filling the rest, and the floating pieces and dialogs above. The chrome never covers the chart: floating pieces take no touches outside their own controls.
@MainActor
public struct NenChartChrome: View {
    private let model: NenChartModel
    private let theme: NenTheme
    private let components: NenComponents
    private let slots: NenSlots
    private let pieces: Set<NenPiece>
    private let feeds: [NenFeedEntry]
    private let settings: NenSettingsPersistence?
    private let content: (() -> AnyView)?
    @State private var frames: [String: CGRect] = [:]
    @State private var host: NenProHost?

    /// - Parameters:
    ///   - model: The chart to draw. It must outlive the view.
    ///   - theme: The colour mode and density. The default is dark with the compact density.
    ///   - components: Host views that replace built-in controls and containers.
    ///   - slots: Host views that fill named places in the pieces.
    ///   - pieces: The pieces to show; all of them by default.
    ///   - feeds: The datafeeds the symbol picker lists; the symbol button stays disabled while it is empty.
    ///   - settings: Where chart settings and templates are saved; nil keeps them in memory.
    ///   - content: Fills the chart area in place of the model's own chart view; nil draws the model's chart view.
    public init(
        model: NenChartModel,
        theme: NenTheme = NenTheme(),
        components: NenComponents = NenComponents(),
        slots: NenSlots = NenSlots(),
        pieces: Set<NenPiece> = NenPiece.all,
        feeds: [NenFeedEntry] = [],
        settings: NenSettingsPersistence? = nil,
        content: (() -> AnyView)? = nil
    ) {
        self.content = content
        self.model = model
        self.theme = theme
        self.components = components
        self.slots = slots
        self.pieces = pieces
        self.feeds = feeds
        self.settings = settings
    }

    public var body: some View {
        ZStack {
            layout
            popups
        }
        .background(theme.color(NenTokenName.backgroundSurface).ignoresSafeArea())
        .environment(\.nenTheme, theme)
        .nenComponents(components)
        .nenSlots(slots)
        .onPreferenceChange(NenFrameKey.self) { frames = $0 }
        .onAppear(perform: startHost)
        .onAppear(perform: applyPreset)
        .onChange(of: theme.mode) { _ in applyPreset() }
        .onChange(of: pieces) { _ in applyPreset() }
        .onChange(of: model.chartId) { _ in
            applyPreset()
            host?.stop()
            host = nil
            startHost()
        }
        .onDisappear {
            host?.stop()
            host = nil
        }
    }

    private func applyPreset() {
        guard content != nil else { return }
        try? model.applyChartPreset(for: theme.mode, hidesCoreLegend: pieces.contains(.legend))
    }

    private var layout: some View {
        VStack(spacing: 0) {
            if pieces.contains(.toolbar) {
                NenToolbar(chart: model)
                    .id(model.chartId)
            }
            HStack(spacing: 0) {
                if pieces.contains(.drawingBar) {
                    NenDrawingBar(chart: model)
                        .id(model.chartId)
                }
                content?() ?? AnyView(NenChartArea(model: model, pieces: pieces))
            }
        }
        .nenReportFrame(NenFrameId.layout)
    }

    private var popupFrames: [String: CGRect] {
        let layer = frames[NenFrameId.layout]?.origin ?? .zero
        return frames.mapValues { $0.offsetBy(dx: -layer.x, dy: -layer.y) }
    }

    private var popups: some View {
        let origin = frames[NenFrameId.chart]?.origin ?? .zero
        return ZStack {
            if pieces.contains(.symbolPicker) {
                NenSymbolPicker(chart: model)
            }
            if pieces.contains(.toolbar) {
                NenToolbarMenus(chart: model, frames: popupFrames)
            }
            if pieces.contains(.contextMenu) {
                NenContextMenu(chart: model, origin: origin)
            }
            if pieces.contains(.crosshairMenu) {
                NenCrosshairMenu(chart: model, origin: origin)
            }
            if pieces.contains(.noteEditor) {
                NenNoteEditor(chart: model)
            }
            if pieces.contains(.chartContentsDialog) {
                NenChartContentsDialog(chart: model)
            }
            if pieces.contains(.chartSettings) {
                NenChartSettings(chart: model)
            }
            if pieces.contains(.drawingSettings) {
                NenDrawingSettings(chart: model)
            }
        }
        .id(model.chartId)
    }

    private func startHost() {
        guard host == nil else { return }
        let started = NenProHost(chart: model, feeds: feeds, settings: settings ?? NenMemorySettings())
        started.start()
        host = started
    }
}
