import SwiftUI

@MainActor
struct NenTradingOverlayView: View {
    let chart: NenChartModel
    let pieces: Set<NenTradingPiece>
    let chromePieces: Set<NenPiece>
    @Environment(\.nenTheme) private var theme

    var body: some View {
        ZStack {
            panel
                .padding(.top, chromePieces.contains(.toolbar) ? theme.size(NenTokenName.toolbarHeight) : 0)
                .padding(.leading, chromePieces.contains(.drawingBar) ? theme.size(NenTokenName.drawingBarWidth) : 0)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            if pieces.contains(.pineInputs) {
                NenPineInputs(chart: chart)
            }
            if pieces.contains(.strategyTester) {
                NenStrategyDialogs(chart: chart)
            }
            if pieces.contains(.scriptEditor) {
                NenScriptEditor(chart: chart, isStrategyInTester: pieces.contains(.strategyTester))
            }
        }
    }

    @ViewBuilder
    private var panel: some View {
        if pieces.contains(.strategyTester) {
            NenStrategyTester(chart: chart, hasResults: pieces.contains(.resultsPanel))
        } else if pieces.contains(.resultsPanel) {
            ScrollView {
                NenResultsPanel(chart: chart)
                    .padding(theme.size(NenTokenName.gapBase))
            }
            .frame(maxWidth: theme.size(NenTradingTokenName.dialogWidth))
            .background(theme.color(NenTokenName.backgroundSurface))
        }
    }
}
