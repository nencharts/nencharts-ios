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
    @Environment(\.nenTheme) private var theme

    private var dialogSpec: NenSpec { NenSpec(kind: "dialog", theme: theme) }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            NenSlotView(name: NenTradingSlotName.resultsPanelHeader)
            tabBar
            tabContent
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .nenIdentifier("resultsPanel")
    }

    private var tabBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: dialogSpec.style("tabs").gap) {
                ForEach(model.tabs, id: \.id) { tab in
                    let isSelected = tab.id == model.activeTab
                    Button {
                        send(NenResultsPanelAction.selectTab(id: tab.id))
                    } label: {
                        Text(tab.label)
                    }
                    .buttonStyle(NenPressStyle(spec: dialogSpec, part: "tab", selected: isSelected))
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .nenIdentifier("resultsPanel.tab." + tab.id)
                }
            }
            .nenSurface(dialogSpec.style("tabs"))
        }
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
