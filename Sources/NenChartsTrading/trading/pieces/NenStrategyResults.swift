import SwiftUI

private enum StrategyResultsText {
    static let warningIcon = "warning"
}

/// The Results, Monte Carlo and Sweep tabs of the Strategy panel. They draw the backtest results panel's store with the tester's model: the Results tab draws the panel's tabs named by `subTabIds` as sub tabs, and the Monte Carlo tab draws the panel's Monte Carlo content.
@MainActor
struct NenStrategyResults: View {
    let chart: NenChartModel
    let tester: NenStrategyTesterModel
    let send: (NenStrategyTesterAction) -> Void

    var body: some View {
        NenStoreView(chart: chart, kind: NenResultsPanelAction.kind) { (panel: NenResultsPanelModel, store) in
            NenStrategyResultsContent(tester: tester, panel: panel, send: send, sendPanel: { store.send($0) })
        }
    }
}

@MainActor
struct NenStrategyResultsContent: View {
    let tester: NenStrategyTesterModel
    let panel: NenResultsPanelModel
    let send: (NenStrategyTesterAction) -> Void
    let sendPanel: (NenResultsPanelAction) -> Void
    @Environment(\.nenTheme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(theme.size(NenTokenName.gapBase))
            }
            footer
        }
        .onAppear {
            showPanelTab(for: tester.activeTab)
        }
        .onChange(of: tester.activeTab) { showPanelTab(for: $0) }
        .nenIdentifier("strategyResults")
    }

    private func showPanelTab(for tab: NenStrategyTab) {
        switch tab {
        case .monteCarlo: sendPanel(NenResultsPanelAction.selectTab(id: NenResultsTabId.monteCarlo.rawValue))
        case .results: sendPanel(NenResultsPanelAction.selectTab(id: NenResultsTabId.trades.rawValue))
        default: break
        }
    }

    @ViewBuilder
    private var content: some View {
        switch tester.activeTab {
        case .monteCarlo:
            note(tester.monteCarlo.intro)
            if let monteCarlo = panel.monteCarlo, panel.activeTab == NenResultsTabId.monteCarlo.rawValue {
                NenMonteCarlo(
                    panel: monteCarlo,
                    run: { sendPanel(NenResultsPanelAction.runMonteCarlo) },
                    setOption: { row, value in
                        sendPanel(NenResultsPanelAction.setMonteCarloRow(id: row, value: NenControlValue(any: value)))
                    },
                    units: tester.monteCarlo.optionUnits,
                    showsRunButton: false
                )
            }
        case .sweep:
            NenStrategySweepBody(
                sweep: tester.sweep,
                setRow: { row, value in send(NenStrategyTesterAction.setRow(id: row, value: NenControlValue(any: value))) },
                press: { send(NenStrategyTesterAction.press(id: $0)) },
                apply: { send(NenStrategyTesterAction.applySweep(inputs: $0)) }
            )
        default:
            resultsBody
        }
    }

    @ViewBuilder
    private var resultsBody: some View {
        if let stale = tester.results.staleLine {
            HStack(spacing: theme.size(NenTokenName.gapSmall)) {
                NenIcon(StrategyResultsText.warningIcon, size: theme.size(NenTokenName.iconSize))
                    .foregroundColor(theme.color(NenTradingTokenName.warning))
                note(stale)
            }
            .nenIdentifier("strategyResults.stale")
        }
        if let status = tester.statusLine {
            Text(status)
                .font(.system(size: theme.size(NenTokenName.fontSizeBase)))
                .foregroundColor(theme.color(tester.isError ? NenTradingTokenName.danger : NenTokenName.objectSecondary))
                .nenIdentifier("strategyTester.status")
        }
        if tester.results.hasRun {
            NenSlotView(name: NenTradingSlotName.strategyTesterResults)
            NenResultsPanelContent(
                model: panel, send: sendPanel,
                shownTabs: Set(tester.results.subTabIds)
            )
        } else {
            VStack(spacing: theme.size(NenTokenName.gapBase)) {
                Text(tester.results.emptyTitle)
                    .font(.system(size: theme.size(NenTradingTokenName.fontSizeTitle)))
                    .foregroundColor(theme.color(NenTokenName.objectStrong))
                note(tester.results.emptyBody)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .nenIdentifier("strategyResults.empty")
        }
    }

    @ViewBuilder
    private var footer: some View {
        switch tester.activeTab {
        case .monteCarlo:
            let footer = tester.monteCarlo.footer
            let label = panel.monteCarlo?.runButton.label ?? footer.button.label
            footerBox(
                button: NenButtons.model(id: footer.button.id, label: label, variant: footer.button.variant, state: footer.button.state),
                reason: footer.reason,
                act: { sendPanel(NenResultsPanelAction.runMonteCarlo) }
            )
        case .sweep:
            let footer = tester.sweep.footer
            footerBox(button: footer.button, reason: footer.reason, act: { send(NenStrategyTesterAction.press(id: footer.button.id)) })
        default:
            EmptyView()
        }
    }

    private func footerBox(button: NenButtonModel, reason: String?, act: @escaping () -> Void) -> some View {
        VStack(spacing: theme.size(NenTokenName.gapSmall)) {
            NenButton(model: button, act: { _ in act() })
            if let reason {
                note(reason).multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(theme.size(NenTokenName.gapBase))
        .overlay(alignment: .top) {
            theme.color(NenTokenName.border).frame(height: theme.size(NenTokenName.borderWidth))
        }
        .nenIdentifier("strategyResults.footer")
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
            .foregroundColor(theme.color(NenTokenName.objectSecondary))
    }
}
