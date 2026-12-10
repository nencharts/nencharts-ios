import SwiftUI

private enum StrategyTesterText {
    static let strategiesId = "strategies"
    static let strategiesLabel = "Strategies"
    static let closeId = "close"
    static let closeLabel = "Close"
}

/// The strategy tester panel along the leading edge of the chart: its title, the Strategies and Close buttons, the strategy's settings, its action buttons, the status line, the host's `strategyTester.results` slot and, with `hasResults`, the backtest results panel.
@MainActor
public struct NenStrategyTester: View {
    private let chart: NenChartModel
    private let hasResults: Bool

    /// - Parameters:
    ///   - chart: The chart that owns the store.
    ///   - hasResults: Whether the results panel shows inside the tester, below its status line.
    public init(chart: NenChartModel, hasResults: Bool = true) {
        self.chart = chart
        self.hasResults = hasResults
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenStrategyTesterAction.kind) { (model: NenStrategyTesterModel, store) in
            NenStrategyTesterContent(model: model, send: { store.send($0) }) {
                if hasResults {
                    NenResultsPanel(chart: chart)
                }
            }
        }
    }
}

@MainActor
struct NenStrategyTesterContent<Results: View>: View {
    let model: NenStrategyTesterModel
    let send: (NenStrategyTesterAction) -> Void
    @ViewBuilder let results: Results
    @Environment(\.nenTheme) private var theme

    var body: some View {
        if model.open {
            VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
                        if let hint = model.hint {
                            text(hint, color: theme.color(NenTokenName.objectSecondary))
                        }
                        NenSettingsRows(sections: model.sections) { row, value in
                            send(NenStrategyTesterAction.setRow(id: row, value: NenControlValue(any: value)))
                        }
                        buttons
                        if let status = model.statusLine {
                            text(status, color: theme.color(model.isError ? NenTradingTokenName.backgroundInteractive : NenTokenName.objectSecondary))
                                .nenIdentifier("strategyTester.status")
                        }
                        NenSlotView(name: NenTradingSlotName.strategyTesterResults)
                        results
                    }
                }
            }
            .padding(theme.size(NenTokenName.gapBase))
            .frame(maxWidth: theme.size(NenTradingTokenName.dialogWidth), maxHeight: .infinity, alignment: .topLeading)
            .background(theme.color(NenTokenName.backgroundSurface))
            .overlay(alignment: .trailing) {
                theme.color(NenTokenName.border).frame(width: theme.size(NenTokenName.borderWidth))
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(model.title)
            .nenIdentifier("strategyTester")
        }
    }

    private var header: some View {
        HStack(spacing: theme.size(NenTokenName.gapSmall)) {
            Text(model.title)
                .font(.system(size: theme.size(NenTradingTokenName.fontSizeTitle)))
                .foregroundColor(theme.color(NenTokenName.objectStrong))
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            if model.isStrategiesButtonShown {
                NenButton(
                    model: NenButtons.model(
                        id: StrategyTesterText.strategiesId, label: StrategyTesterText.strategiesLabel, variant: .plain,
                        state: NenItemState(active: false, disabled: false)
                    ),
                    act: { _ in send(NenStrategyTesterAction.openStrategies) }
                )
            }
            NenButton(
                model: NenButtons.model(id: StrategyTesterText.closeId, label: StrategyTesterText.closeLabel, variant: .plain),
                act: { _ in send(NenStrategyTesterAction.setOpen(open: false)) }
            )
        }
    }

    private var buttons: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: theme.size(NenTradingTokenName.fieldWidthText)), spacing: theme.size(NenTokenName.gapBase))],
            alignment: .leading,
            spacing: theme.size(NenTokenName.gapBase)
        ) {
            ForEach(model.buttons, id: \.id) { button in
                NenButton(model: button, act: { _ in send(NenStrategyTesterAction.press(id: button.id)) })
            }
        }
    }

    private func text(_ value: String, color: Color) -> some View {
        Text(value)
            .font(.system(size: theme.size(NenTokenName.fontSizeBase)))
            .foregroundColor(color)
    }
}
