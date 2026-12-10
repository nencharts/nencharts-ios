import SwiftUI

/// The chart of `model` with the pieces that float above it: the legend, the drawing toolbar, the scroll button and the loading view. Pieces take no touches outside their own controls. It gives `model` the chart styles of the environment's `nenTheme`; with the legend shown, the chart does not draw its own legend.
@MainActor
public struct NenChartArea: View {
    private let model: NenChartModel
    private let pieces: Set<NenPiece>
    private let reportsFrame: Bool
    @Environment(\.nenTheme) private var theme

    /// - Parameters:
    ///   - model: The chart to draw. It must outlive the view.
    ///   - pieces: The pieces to show; all of them by default.
    ///   - reportsFrame: Whether the area reports its frame as the chart frame that anchors the context and crosshair menus. Leave it true for the one chart whose chrome is shown.
    public init(model: NenChartModel, pieces: Set<NenPiece> = NenPiece.all, reportsFrame: Bool = true) {
        self.model = model
        self.pieces = pieces
        self.reportsFrame = reportsFrame
    }

    public var body: some View {
        NenChart(model: model)
            .background(
                GeometryReader { proxy in
                    Color.clear.preference(
                        key: NenFrameKey.self,
                        value: reportsFrame ? [NenFrameId.chart: proxy.frame(in: .global)] : [:]
                    )
                }
            )
            .overlay { floating }
            .onAppear(perform: applyPreset)
            .onChange(of: theme.mode) { _ in applyPreset() }
            .onChange(of: pieces) { _ in applyPreset() }
            .onChange(of: model.chartId) { _ in applyPreset() }
    }

    private func applyPreset() {
        try? model.applyChartPreset(for: theme.mode, hidesCoreLegend: pieces.contains(.legend))
    }

    private var floating: some View {
        ZStack {
            if pieces.contains(.legend) {
                NenLegend(chart: model)
            }
            if pieces.contains(.drawingToolbar) {
                NenDrawingToolbar(chart: model)
            }
            if pieces.contains(.scrollButton) {
                NenScrollButton(chart: model)
            }
            if pieces.contains(.loadingView) {
                NenLoadingView(chart: model)
            }
        }
        .id(model.chartId)
    }
}
