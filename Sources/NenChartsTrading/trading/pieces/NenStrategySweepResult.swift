import SwiftUI

/// A finished sweep: the summary with Edit, the heading, and one line per ranked combination with Apply, then the Current line.
@MainActor
struct NenStrategySweepResultView: View {
    let result: NenStrategySweepResult
    let press: (String) -> Void
    let apply: ([String: NenControlValue]) -> Void
    @Environment(\.nenTheme) private var theme

    private var spec: NenSpec { NenSpec(kind: "table", theme: theme) }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            HStack(spacing: theme.size(NenTokenName.gapBase)) {
                note(result.summary).frame(maxWidth: .infinity, alignment: .leading)
                NenButton(model: result.editButton, act: { _ in press(result.editButton.id) })
            }
            note(result.heading)
            VStack(spacing: 0) {
                header
                ForEach(Array(result.rows.enumerated()), id: \.offset) { _, row in
                    rowView(row)
                }
            }
            .nenSurface(spec.style("root"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .nenIdentifier("sweep.result")
    }

    private var header: some View {
        HStack(spacing: 0) {
            cellText(result.rankLabel, alignment: .leading)
            ForEach(Array(result.columns.enumerated()), id: \.offset) { _, column in
                cellText(column, alignment: .trailing)
            }
            Color.clear.frame(maxWidth: .infinity)
        }
        .nenSurface(spec.style("header"))
    }

    private func rowView(_ row: NenStrategySweepResultRow) -> some View {
        HStack(spacing: 0) {
            cellText(row.rankText, alignment: .leading)
                .foregroundColor(theme.color(NenTokenName.objectSecondary))
            ForEach(Array(row.cells.enumerated()), id: \.offset) { _, cell in
                cellText(cell.text, alignment: .trailing)
                    .foregroundColor(theme.color(of: cell.tone) ?? theme.color(row.isCurrent ? NenTokenName.objectSecondary : NenTokenName.objectPrimary))
            }
            action(row).frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(spec.style("cell").padding)
        .nenSurface(spec.style("row", selected: row.isBest))
        .nenIdentifier("sweep.row." + (row.rank.map { String($0) } ?? "current"))
    }

    @ViewBuilder
    private func action(_ row: NenStrategySweepResultRow) -> some View {
        if row.canApply {
            NenButton(
                model: NenButtons.model(id: row.actionLabel, label: row.actionLabel, variant: .plain),
                act: { _ in apply(row.inputs) }
            )
        } else {
            note(row.actionLabel)
        }
    }

    private func cellText(_ text: String, alignment: Alignment) -> some View {
        Text(text).frame(maxWidth: .infinity, alignment: alignment)
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
            .foregroundColor(theme.color(NenTokenName.objectSecondary))
    }
}
