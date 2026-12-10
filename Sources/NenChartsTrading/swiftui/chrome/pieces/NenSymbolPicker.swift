import SwiftUI

private enum SymbolPickerText {
    static let dialogId = "symbolPicker"
    static let title = "Symbols"
    static let footerSlot = "symbolPicker.footer"
    static let listRows: CGFloat = 10
    static let addFavourite = "Add to favourites"
    static let removeFavourite = "Remove from favourites"
    static let starIcon = "star"
    static let starFilledIcon = "starFilled"
}

/// The symbol dialog: the chart's symbol, a search field, the feeds and the markets, with a star for favourites.
@MainActor
public struct NenSymbolPicker: View {
    private let chart: NenChartModel

    /// - Parameter chart: The chart that owns the store.
    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenSymbolPickerAction.kind) { (model: NenSymbolPickerModel, store) in
            NenSymbolPickerContent(model: model, store: store)
        }
    }
}

@MainActor
private struct NenSymbolPickerContent: View {
    let model: NenSymbolPickerModel
    let store: NenChromeStore<NenSymbolPickerModel>
    @Environment(\.nenTheme) private var theme

    private var hasStars: Bool {
        model.hasFavourites
    }

    private var dialog: NenDialogModel {
        NenDialogModel(actions: [], id: SymbolPickerText.dialogId, open: model.open, size: .form, title: SymbolPickerText.title)
    }

    var body: some View {
        NenDialog(model: dialog, act: { _ in store.send(NenSymbolPickerAction.setOpen(open: false)) }) {
            VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
                if let current = model.current {
                    currentLine(current)
                }
                NenPickSearch(
                    search: model.search,
                    change: { store.send(NenSymbolPickerAction.setSearch(text: $0)) },
                    submit: { store.send(NenSymbolPickerAction.pickHighlighted) }
                )
                NenPickTabs(
                    tabs: model.feeds.map { NenDialogTab(id: $0.id, label: $0.label) },
                    selected: model.feeds.first { $0.state.active }?.id,
                    select: { store.send(NenSymbolPickerAction.browseFeed(id: $0)) }
                )
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if let message = model.message {
                            NenPickDescription(text: message)
                        }
                        list
                    }
                }
                .frame(height: theme.size(NenTokenName.rowHeight) * SymbolPickerText.listRows, alignment: .top)
                NenSlotView(name: SymbolPickerText.footerSlot)
            }
        }
    }

    private func currentLine(_ current: NenCurrentSymbol) -> some View {
        HStack(spacing: theme.size(NenTokenName.gapSmall)) {
            NenPickName(text: current.ticker)
            if let description = current.description {
                NenPickDescription(text: description)
            }
            NenPickLabel(text: current.feedLabel)
            Spacer(minLength: 0)
            if hasStars {
                star(feed: current.feed, ticker: current.ticker, isFavourite: current.isFavourite)
            }
        }
    }

    private var list: some View {
        let rows = Dictionary((model.rows ?? []).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return LazyVStack(spacing: NenSpec(kind: NenPickText.pickList, theme: theme).style("list").gap) {
            ForEach(model.markets, id: \.id) { market in
                if let row = rows[market.id] {
                    NenPickRow(
                        icon: nil,
                        isSelected: market.state.active,
                        isHighlighted: market.id == model.highlighted,
                        press: { store.send(NenSymbolPickerAction.pick(ticker: market.id)) }
                    ) {
                        HStack(spacing: theme.size(NenTokenName.gapSmall)) {
                            NenPickName(text: row.ticker)
                            if let description = row.description {
                                NenPickDescription(text: description)
                            }
                            if let venue = row.venue {
                                NenPickLabel(text: venue)
                            }
                        }
                    } trailing: {
                        if hasStars {
                            star(feed: row.feed, ticker: row.ticker, isFavourite: row.isFavourite)
                        }
                    }
                }
            }
        }
    }

    private func star(feed: String, ticker: String, isFavourite: Bool) -> some View {
        Button {
            store.send(NenSymbolPickerAction.toggleFavourite(feed: feed, ticker: ticker))
        } label: {
            NenIcon(isFavourite ? SymbolPickerText.starFilledIcon : SymbolPickerText.starIcon, size: theme.size(NenTokenName.iconSize))
                .foregroundColor(theme.color(isFavourite ? NenTokenName.objectStrong : NenTokenName.objectIcon))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isFavourite ? SymbolPickerText.removeFavourite : SymbolPickerText.addFavourite)
    }
}
