import SwiftUI

private enum DataTableText {
    static let prevId = "prev"
    static let nextId = "next"
    static let ascendingMark = "▲"
    static let descendingMark = "▼"
}

/// Draws a data table: sortable headers, a row per key, row selection and paging. Rows are created only as they scroll into view when the table sits in a scroll view.
@MainActor
public struct NenDataTableView: View {
    private let model: NenDataTable
    private let sort: (String) -> Void
    private let page: (Int) -> Void
    private let select: (String) -> Void
    @Environment(\.nenTheme) private var theme

    /// - Parameters:
    ///   - model: The table to draw.
    ///   - sort: Called with the id of a column whose header was pressed; headers press only while the table has a sort.
    ///   - page: Called with the page to show when the previous or next button is pressed.
    ///   - select: Called with the key of a row that was pressed; rows press only while the table is selectable.
    public init(
        model: NenDataTable,
        sort: @escaping (String) -> Void = { _ in },
        page: @escaping (Int) -> Void = { _ in },
        select: @escaping (String) -> Void = { _ in }
    ) {
        self.model = model
        self.sort = sort
        self.page = page
        self.select = select
    }

    private var spec: NenSpec { NenSpec(kind: "table", theme: theme) }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            VStack(spacing: 0) {
                header
                LazyVStack(spacing: 0) {
                    ForEach(model.rows, id: \.key) { row in
                        rowView(row)
                    }
                }
            }
            .nenSurface(spec.style("root"))
            if model.pager.isShown {
                footer
            }
        }
        .nenIdentifier("dataTable." + model.id)
    }

    private var header: some View {
        HStack(spacing: 0) {
            ForEach(Array(model.columns.enumerated()), id: \.element.id) { _, column in
                headerCell(column)
            }
        }
        .nenSurface(spec.style("header"))
    }

    @ViewBuilder
    private func headerCell(_ column: NenTableColumn) -> some View {
        let sorted = model.sort?.columnId == column.id ? model.sort : nil
        let label = HStack(spacing: theme.size(NenTokenName.gapSmall)) {
            Text(column.label)
            if let sorted {
                Text(sorted.direction == .asc ? DataTableText.ascendingMark : DataTableText.descendingMark)
            }
        }
        .frame(maxWidth: .infinity, alignment: column.isNumeric ? .trailing : .leading)
        if model.sort != nil {
            Button { sort(column.id) } label: { label }
                .buttonStyle(.plain)
                .accessibilityAddTraits(sorted == nil ? [] : .isSelected)
                .nenIdentifier("dataTable.header." + column.id)
        } else {
            label
        }
    }

    @ViewBuilder
    private func rowView(_ row: NenTableRow) -> some View {
        let isSelected = model.selectedRow == row.key
        let cells = HStack(spacing: 0) {
            ForEach(Array(row.cells.enumerated()), id: \.offset) { index, cell in
                Text(cell.text)
                    .foregroundColor(theme.color(of: cell.tone))
                    .frame(maxWidth: .infinity, alignment: model.columns[safe: index]?.isNumeric == true ? .trailing : .leading)
            }
        }
        .padding(spec.style("cell").padding)
        .opacity(row.isMuted ? NenTradingMetric.mutedOpacity : NenTradingMetric.fullOpacity)
        if model.isSelectable {
            Button { select(row.key) } label: { cells }
                .buttonStyle(NenPressStyle(spec: spec, part: "row", selected: isSelected))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .nenIdentifier("dataTable.row." + row.key)
        } else {
            cells
                .nenSurface(spec.style("row"))
                .nenIdentifier("dataTable.row." + row.key)
        }
    }

    private var footer: some View {
        HStack(spacing: theme.size(NenTokenName.gapBase)) {
            NenButton(
                model: NenButtons.model(
                    id: DataTableText.prevId, label: model.prevLabel, variant: .secondary,
                    state: NenItemState(active: false, disabled: model.pager.page <= 0)
                ),
                act: { _ in page(model.pager.page - 1) }
            )
            Text("\(model.pager.page + 1) / \(model.pager.pageCount) (\(model.pager.total))")
                .foregroundColor(theme.color(NenTokenName.objectSecondary))
            NenButton(
                model: NenButtons.model(
                    id: DataTableText.nextId, label: model.nextLabel, variant: .secondary,
                    state: NenItemState(active: false, disabled: model.pager.page >= model.pager.pageCount - 1)
                ),
                act: { _ in page(model.pager.page + 1) }
            )
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
