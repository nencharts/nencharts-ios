import SwiftUI

private enum ResultsPanelText {
    static let symbolSelectorId = "backtest-symbol"
    static let windowSelectorId = "backtest-window"
    static let summaryIdentifier = "backtest-summary"
}

/// The backtest results panel: the host's `resultsPanel.header` slot, the tabs, and the active tab's summary tiles, Long and Short table, data table, heatmap or Monte Carlo content. A tab the host adds fills the slot `resultsPanel.tab.<tab id>`.
@MainActor
public struct NenResultsPanel: View {
    private let chart: NenChartModel

    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenResultsPanelAction.kind) { (model: NenResultsPanelModel, store) in
            NenResultsPanelContent(model: model, send: { store.send($0) })
        }
    }
}

@MainActor
struct NenResultsPanelContent: View {
    let model: NenResultsPanelModel
    let send: (NenResultsPanelAction) -> Void
    var shownTabs: Set<String>?
    @Environment(\.nenTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            NenSlotView(name: NenTradingSlotName.resultsPanelHeader)
            if let headline = model.headline {
                NenHeadlineStrip(headline: headline)
            }
            tabBar
            tabContent
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .nenIdentifier("resultsPanel")
    }

    private var tabBar: some View {
        NenPanelTabs(
            tabs: model.tabs.filter { shownTabs?.contains($0.id) ?? true }.map {
                NenPanelTab(id: $0.id, label: $0.label, isSelected: $0.id == model.activeTab, isDisabled: false)
            },
            isSub: shownTabs != nil,
            choose: { send(NenResultsPanelAction.selectTab(id: $0)) }
        )
        .nenIdentifier("resultsPanel.tabs")
    }

    @ViewBuilder
    private var tabContent: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            if let active = model.tabs.first(where: { $0.host && $0.id == model.activeTab }) {
                NenSlotView(name: NenTradingSlotName.resultsPanelTab(active.id))
            }
            if let summary = model.summary {
                NenMetricTiles(items: summary, identifier: ResultsPanelText.summaryIdentifier)
            }
            if let split = model.split {
                NenLongShortTable(items: split)
            }
            if let monteCarlo = model.monteCarlo {
                NenMonteCarlo(
                    panel: monteCarlo,
                    run: { send(NenResultsPanelAction.runMonteCarlo) },
                    setOption: { row, value in
                        send(NenResultsPanelAction.setMonteCarloRow(id: row, value: NenControlValue(any: value)))
                    }
                )
            }
            if let searchLine = model.searchLine {
                Text(searchLine).foregroundColor(theme.color(NenTokenName.objectSecondary))
            }
            if !model.selectors.isEmpty {
                NenSelectors(selectors: model.selectors, choose: chooseSelector)
            }
            if let showSweep = model.showSweep {
                NenButton(model: showSweep, act: { _ in send(NenResultsPanelAction.showSweep) })
            }
            if let table = model.table {
                NenDataTableView(
                    model: table,
                    sort: { send(NenResultsPanelAction.sortBy(columnId: $0)) },
                    page: { send(NenResultsPanelAction.setPage(page: $0)) },
                    select: { send(NenResultsPanelAction.selectRow(key: $0)) }
                )
            }
            ForEach(Array(model.failedLines.enumerated()), id: \.offset) { _, line in
                Text(line).foregroundColor(theme.color(NenTokenName.objectSecondary))
            }
            if let heatmap = model.heatmap {
                NenHeatmap(
                    model: heatmap,
                    setX: { send(NenResultsPanelAction.setHeatmapX(name: $0)) },
                    setY: { send(NenResultsPanelAction.setHeatmapY(name: $0)) }
                )
            }
        }
    }

    private func chooseSelector(_ selectorId: String, _ index: Int) {
        switch selectorId {
        case ResultsPanelText.symbolSelectorId: send(NenResultsPanelAction.selectSymbol(index: index))
        case ResultsPanelText.windowSelectorId: send(NenResultsPanelAction.selectWindow(index: index))
        default: break
        }
    }
}
