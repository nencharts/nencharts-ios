import SwiftUI

private enum ChartContentsText {
    static let seriesTab = "series"
    static let editLabel = "Edit"
    static let tabKey = "tab"
    static let heightToken = "dialog-height-large"
}

/// The dialog that lists series, indicators and strategies in tabs, with search, descriptions and the footer actions of the open tab.
@MainActor
public struct NenChartContentsDialog: View {
    private let chart: NenChartModel

    /// - Parameter chart: The chart that owns the store.
    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenChartContentsDialogAction.kind) { (model: NenChartContentsModel, store) in
            NenChartContentsContent(model: model, store: store)
        }
    }
}

@MainActor
private struct NenChartContentsContent: View {
    let model: NenChartContentsModel
    let store: NenChromeStore<NenChartContentsModel>
    @Environment(\.nenTheme) private var theme

    private var isOneLine: Bool { model.dialog.tab == ChartContentsText.seriesTab }

    var body: some View {
        NenDialog(model: model.dialog, act: act) {
            VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
                NenPickSearch(search: model.search, change: { store.send(NenChartContentsDialogAction.setSearch(text: $0)) })
                LazyVStack(spacing: NenSpec(kind: NenPickText.pickList, theme: theme).style("list").gap) {
                    ForEach(entries, id: \.id) { entry in
                        switch entry {
                        case .heading(_, let text):
                            NenPickSection(text: text)
                        case .row(let row):
                            rowView(row)
                        }
                    }
                }
            }
            .frame(minHeight: theme.size(ChartContentsText.heightToken), alignment: .top)
        }
    }

    private func act(_ value: Any) {
        if let id = value as? String {
            store.send(NenChartContentsDialogAction.press(id: id))
        } else if let fields = value as? [String: Any], let tab = fields[ChartContentsText.tabKey] as? String {
            store.send(NenChartContentsDialogAction.selectTab(tab: tab))
        } else {
            store.send(NenChartContentsDialogAction.close)
        }
    }

    private enum Entry {
        case heading(id: String, text: String)
        case row(NenContentRow)

        var id: String {
            switch self {
            case .heading(let id, _): return id
            case .row(let row): return row.id
            }
        }
    }

    private var entries: [Entry] {
        var result: [Entry] = []
        var section: String?
        for row in model.rows {
            if let next = row.section, next != section {
                result.append(.heading(id: "section:" + next, text: next))
            }
            section = row.section
            result.append(.row(row))
        }
        return result
    }

    private func rowView(_ row: NenContentRow) -> some View {
        NenPickRow(
            icon: row.icon,
            isSelected: row.active,
            press: { store.send(NenChartContentsDialogAction.press(id: row.id)) }
        ) {
            lines(row)
        } trailing: {
            if let editId = row.editId {
                NenButton(
                    model: NenButtons.model(id: editId, label: ChartContentsText.editLabel, variant: .secondary),
                    act: { _ in store.send(NenChartContentsDialogAction.press(id: editId)) }
                )
            }
        }
    }

    private func isLabelShown(_ row: NenContentRow) -> Bool {
        !row.label.isEmpty && row.label != row.name
    }

    @ViewBuilder
    private func lines(_ row: NenContentRow) -> some View {
        let gap = theme.size(NenTokenName.gapSmall)
        if isOneLine {
            HStack(spacing: gap) {
                NenPickName(text: row.name)
                if let description = row.description {
                    NenPickDescription(text: description)
                }
            }
        } else {
            HStack(spacing: gap) {
                NenPickName(text: row.name)
                if isLabelShown(row) {
                    NenPickLabel(text: row.label)
                }
            }
            if let description = row.description {
                NenPickDescription(text: description)
            }
        }
    }
}
