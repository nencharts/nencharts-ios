import SwiftUI

/// Titled groups of strategy setting rows: each row has its label and hint, its control with the unit inside a number field or after another control, and a partner control on the same line. A control that holds the default is drawn dimmed.
@MainActor
struct NenStrategySettingGroups: View {
    let groups: [NenStrategySettingsGroup]
    let change: (String, Any) -> Void
    @Environment(\.nenTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            ForEach(groups, id: \.id) { group in
                if !group.title.isEmpty {
                    Text(group.title)
                        .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
                        .foregroundColor(theme.color(NenTokenName.objectSecondary))
                        .padding(.top, theme.size(NenTokenName.gapBase))
                        .accessibilityAddTraits(.isHeader)
                }
                ForEach(group.rows.filter { $0.row.visible }, id: \.row.id) { row in
                    rowView(row)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .nenIdentifier("strategySettings")
    }

    @ViewBuilder
    private func rowView(_ row: NenStrategySettingRow) -> some View {
        Group {
            if row.layout == .inline {
                inlineRow(row)
            } else {
                fullWidthRow(row)
            }
        }
        .frame(minHeight: theme.size(NenTokenName.rowHeight))
        .nenIdentifier("strategySettings.row." + row.row.id)
    }

    private func inlineRow(_ row: NenStrategySettingRow) -> some View {
        HStack(alignment: .center, spacing: theme.size(NenTokenName.gapBase)) {
            VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapSmall)) {
                Text(row.row.label)
                    .font(.system(size: theme.size(NenTokenName.fontSizeBase)))
                    .foregroundColor(theme.color(NenTokenName.objectPrimary))
                hint(row.hint)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            control(row.row, layout: row.layout, unit: row.unit, valueText: row.valueText, isDefault: row.isDefault)
            if let partner = row.partner {
                control(partner.row, layout: row.layout, unit: partner.unit, valueText: partner.valueText, isDefault: partner.isDefault)
            }
        }
    }

    private func fullWidthRow(_ row: NenStrategySettingRow) -> some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapSmall)) {
            control(row.row, layout: row.layout, unit: row.unit, valueText: row.valueText, isDefault: row.isDefault)
                .frame(maxWidth: .infinity, alignment: .leading)
            hint(row.hint)
        }
    }

    @ViewBuilder
    private func hint(_ text: String?) -> some View {
        if let text {
            Text(text)
                .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
                .foregroundColor(theme.color(NenTokenName.objectSecondary))
        }
    }

    @ViewBuilder
    private func control(_ row: NenRow, layout: NenSettingRowLayout, unit: String?, valueText: String?, isDefault: Bool) -> some View {
        Group {
            if layout == .segmented, case .select(let label, let options, let value) = row.control {
                NenStrategySegmented(options: options, value: value, label: label) { change(row.id, $0) }
            } else if case .number = row.control {
                NenControlView(control: row.control, numberOptions: NenNumberOptions(hasSteppers: false, unit: unit, valueText: valueText)) {
                    change(row.id, $0)
                }
            } else {
                HStack(spacing: theme.size(NenTokenName.gapSmall)) {
                    NenControlView(control: row.control) { change(row.id, $0) }
                    if let unit {
                        Text(unit)
                            .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
                            .foregroundColor(theme.color(NenTokenName.objectSecondary))
                    }
                }
            }
        }
        .fixedSize(horizontal: layout == .inline, vertical: false)
        .disabled(row.disabled)
        .opacity(isDefault ? NenTradingMetric.defaultValueOpacity : NenTradingMetric.fullOpacity)
    }
}
