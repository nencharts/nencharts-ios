import SwiftUI

private enum ResultsText {
    static let longLabel = "Long"
    static let shortLabel = "Short"
}

struct NenMetricTiles: View {
    let items: [NenMetricItem]
    let identifier: String
    @Environment(\.nenTheme) private var theme

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: theme.size(NenTradingTokenName.fieldWidthText)), spacing: theme.size(NenTokenName.gapBase))],
            alignment: .leading,
            spacing: theme.size(NenTokenName.gapBase)
        ) {
            ForEach(items, id: \.key) { item in
                VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapSmall)) {
                    Text(item.label)
                        .foregroundColor(theme.color(NenTokenName.objectSecondary))
                    Text(item.text)
                        .font(.system(size: theme.size(NenTokenName.fontSizeLarge)))
                        .foregroundColor(theme.color(of: item.tone) ?? theme.color(NenTokenName.objectStrong))
                }
                .padding(theme.size(NenTokenName.gapBase))
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.color(NenTokenName.backgroundField))
                .clipShape(RoundedRectangle(cornerRadius: theme.size(NenTokenName.radiusBase)))
                .accessibilityElement(children: .combine)
                .nenIdentifier("metric." + item.key)
            }
        }
        .nenIdentifier(identifier)
    }
}

struct NenLongShortTable: View {
    let items: [NenSplitItem]
    @Environment(\.nenTheme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            row(label: "", long: ResultsText.longLabel, short: ResultsText.shortLabel, isHead: true)
            ForEach(items, id: \.key) { item in
                row(label: item.label, long: item.long, short: item.short, longTone: item.longTone, shortTone: item.shortTone)
            }
        }
        .nenIdentifier("longShort")
    }

    private func row(
        label: String, long: String, short: String,
        longTone: NenCellTone? = nil, shortTone: NenCellTone? = nil, isHead: Bool = false
    ) -> some View {
        let secondary = theme.color(NenTokenName.objectSecondary)
        return HStack(spacing: theme.size(NenTokenName.gapBase)) {
            Text(label).foregroundColor(secondary).frame(maxWidth: .infinity, alignment: .leading)
            Text(long).foregroundColor(isHead ? secondary : theme.color(of: longTone)).frame(maxWidth: .infinity, alignment: .trailing)
            Text(short).foregroundColor(isHead ? secondary : theme.color(of: shortTone)).frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(theme.size(NenTokenName.gapBase))
        .overlay(alignment: .top) {
            theme.color(NenTokenName.border).frame(height: theme.size(NenTokenName.borderWidth))
        }
    }
}

struct NenSelectors: View {
    let selectors: [NenSelectorModel]
    let choose: (String, Int) -> Void
    @Environment(\.nenTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            ForEach(selectors, id: \.id) { selector in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: theme.size(NenTokenName.gapBase)) {
                        Text(selector.title).foregroundColor(theme.color(NenTokenName.objectSecondary))
                        ForEach(Array(selector.labels.enumerated()), id: \.offset) { index, label in
                            let isPicked = index == selector.selected
                            NenButton(
                                model: NenButtons.model(
                                    id: String(index), label: label, variant: isPicked ? .primary : .secondary,
                                    state: NenItemState(active: isPicked, disabled: false)
                                ),
                                act: { _ in choose(selector.id, index) }
                            )
                        }
                    }
                }
                .nenIdentifier("selector." + selector.id)
            }
        }
    }
}

/// The strip above the results tabs: net profit, max drawdown, profit factor and win rate with the line under each, and the equity curve.
struct NenHeadlineStrip: View {
    let headline: NenHeadlineModel
    @Environment(\.nenTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            HStack(alignment: .top, spacing: theme.size(NenTokenName.gapBase)) {
                ForEach(headline.tiles, id: \.key) { tile in
                    VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapSmall)) {
                        Text(tile.label)
                            .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
                            .foregroundColor(theme.color(NenTokenName.objectSecondary))
                        Text(tile.value)
                            .font(.system(size: theme.size(NenTokenName.fontSizeLarge)))
                            .foregroundColor(theme.color(of: tile.tone) ?? theme.color(NenTokenName.objectStrong))
                        Text(tile.sub)
                            .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
                            .foregroundColor(theme.color(of: tile.tone) ?? theme.color(NenTokenName.objectSecondary))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    .nenIdentifier("headline." + tile.key)
                }
            }
            NenEquityLine(values: headline.equity, label: headline.equityLabel)
        }
        .nenIdentifier("headline")
    }
}

private struct NenEquityLine: View {
    let values: [Double]
    let label: String
    @Environment(\.nenTheme) private var theme

    var body: some View {
        Canvas { context, size in
            guard values.count > 1, let low = values.min(), let high = values.max() else { return }
            let span = high - low > 0 ? high - low : NenTradingMetric.fullIntensity
            var line = Path()
            for (index, value) in values.enumerated() {
                let point = CGPoint(
                    x: size.width * CGFloat(index) / CGFloat(values.count - 1),
                    y: size.height * CGFloat(1 - (value - low) / span)
                )
                if index == 0 {
                    line.move(to: point)
                } else {
                    line.addLine(to: point)
                }
            }
            context.stroke(line, with: .color(theme.color(NenTokenName.backgroundInteractive)), lineWidth: theme.size(NenTokenName.borderWidth))
        }
        .frame(maxWidth: .infinity)
        .frame(height: NenTradingMetric.sparklineHeight)
        .accessibilityLabel(label)
        .nenIdentifier("headline.equity")
    }
}
