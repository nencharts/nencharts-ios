import SwiftUI

private enum StrategyTesterText {
    static let closeId = "close"
}

/// The Strategy panel along the leading edge of the chart. With no strategy on the chart it lists the strategies with a search field, New strategy and the Try asking Claude card. With one, it shows the header with the strategy picker and the run button over the tabs Code, Settings, Results, Monte Carlo and Sweep. With `hasResults`, the Results, Monte Carlo and Sweep tabs draw the backtest results panel's content.
@MainActor
public struct NenStrategyTester: View {
    private let chart: NenChartModel
    private let hasResults: Bool

    /// - Parameters:
    ///   - chart: The chart that owns the store.
    ///   - hasResults: Whether the Results, Monte Carlo and Sweep tabs draw the backtest results panel's content.
    public init(chart: NenChartModel, hasResults: Bool = true) {
        self.chart = chart
        self.hasResults = hasResults
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenStrategyTesterAction.kind) { (model: NenStrategyTesterModel, store) in
            NenStrategyTesterContent(
                model: model,
                send: { store.send($0) },
                code: { NenStrategyCode(chart: chart) },
                results: {
                    if hasResults {
                        NenStrategyResults(chart: chart, tester: model, send: { store.send($0) })
                    }
                }
            )
        }
    }
}

@MainActor
struct NenStrategyTesterContent<Code: View, Results: View>: View {
    let model: NenStrategyTesterModel
    let send: (NenStrategyTesterAction) -> Void
    @ViewBuilder let code: Code
    @ViewBuilder let results: Results
    @Environment(\.nenTheme) private var theme

    private var spec: NenSpec { NenSpec(kind: "sidePanel", theme: theme) }

    var body: some View {
        if model.open {
            VStack(alignment: .leading, spacing: 0) {
                switch model.view {
                case .list: listView
                case .strategy: strategyView
                }
            }
            .frame(maxWidth: theme.size(NenTradingTokenName.dialogWidth), maxHeight: .infinity, alignment: .topLeading)
            .background(theme.color(NenTokenName.backgroundSurface))
            .overlay(alignment: .trailing) {
                theme.color(NenTokenName.border).frame(width: theme.size(NenTokenName.borderWidth))
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(model.title)
            .onAppear(perform: sendClock)
            .onChange(of: model.view) { _ in sendClock() }
            .onChange(of: model.activeTab) { _ in sendClock() }
            .onChange(of: model.runStatus) { _ in sendClock() }
            .nenIdentifier("strategyTester")
        }
    }

    private var listView: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: spec.style("header").gap) {
                Text(model.title)
                    .nenText(spec.style("title"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                closeButton
            }
            .nenSurface(spec.style("header"))
            ScrollView {
                VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
                    Text(model.list.intro).nenText(spec.style("subtitle"))
                    list(pickedName: nil)
                    NenStrategyAskCard(card: model.list.askCard)
                }
                .nenSurface(spec.style("body"))
            }
        }
    }

    @ViewBuilder
    private var strategyView: some View {
        if let header = model.header {
            NenStrategyHeader(
                header: header,
                closeLabel: model.closeLabel,
                setPickerOpen: { send(NenStrategyTesterAction.setPickerOpen(isOpen: $0)) },
                press: { send(NenStrategyTesterAction.press(id: $0)) },
                askDelete: { send(NenStrategyTesterAction.askDelete) },
                close: { send(NenStrategyTesterAction.setOpen(open: false)) }
            )
            if header.isPickerOpen {
                ScrollView {
                    list(pickedName: header.name).nenSurface(spec.style("body"))
                }
            } else {
                NenPanelTabs(
                    tabs: model.tabs.map {
                        NenPanelTab(id: $0.id.rawValue, label: $0.label, isSelected: $0.id == model.activeTab, isDisabled: $0.state.disabled)
                    },
                    isSub: false,
                    choose: { id in
                        if let tab = NenStrategyTab(rawValue: id) {
                            send(NenStrategyTesterAction.selectTab(tab: tab))
                        }
                    }
                )
                tabBody
            }
        }
    }

    @ViewBuilder
    private var tabBody: some View {
        switch model.activeTab {
        case .code:
            code.padding(theme.size(NenTokenName.gapBase))
        case .settings:
            ScrollView {
                VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
                    Text(model.settings.note).nenText(spec.style("subtitle"))
                    NenStrategySettingGroups(groups: model.settings.groups) { row, value in
                        send(NenStrategyTesterAction.setRow(id: row, value: NenControlValue(any: value)))
                    }
                }
                .nenSurface(spec.style("body"))
            }
        case .results, .monteCarlo, .sweep:
            results
        }
    }

    private func list(pickedName: String?) -> some View {
        NenStrategyList(
            list: model.list,
            pickedName: pickedName,
            search: { send(NenStrategyTesterAction.setListSearch(text: $0)) },
            pick: { send(NenStrategyTesterAction.pickStrategy(name: $0)) },
            newStrategy: { send(NenStrategyTesterAction.newStrategy(clock: NenHostClock.current())) }
        )
    }

    private var closeButton: some View {
        NenButton(
            model: NenButtons.model(id: StrategyTesterText.closeId, label: model.closeLabel, icon: StrategyTesterText.closeId, variant: .icon),
            act: { _ in send(NenStrategyTesterAction.setOpen(open: false)) }
        )
    }

    private func sendClock() {
        send(NenStrategyTesterAction.setClock(clock: NenHostClock.current()))
    }
}
