import SwiftUI

private enum StrategySweepText {
    static let enabledRowPrefix = "sweep-axis:on:"
    static let fromRowPrefix = "sweep-axis:from:"
    static let toRowPrefix = "sweep-axis:to:"
    static let stepRowPrefix = "sweep-axis:step:"
}

/// The Sweep tab: the inputs to vary with their range and count and the sweep's controls, or, once a sweep finished, its summary and ranked rows.
@MainActor
struct NenStrategySweepBody: View {
    let sweep: NenStrategySweepTab
    let setRow: (String, Any) -> Void
    let press: (String) -> Void
    let apply: ([String: NenControlValue]) -> Void
    @Environment(\.nenTheme) private var theme

    var body: some View {
        if let result = sweep.result {
            NenStrategySweepResultView(result: result, press: press, apply: apply)
        } else {
            setup
        }
    }

    private var setup: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            note(sweep.intro)
            note(sweep.axesTitle)
            ForEach(sweep.axes, id: \.input) { axis in
                axisRow(axis)
            }
            if let combinations = sweep.combinations {
                HStack {
                    note(sweep.combinationsLabel)
                    Spacer(minLength: 0)
                    Text(combinations)
                        .font(.system(size: theme.size(NenTokenName.fontSizeBase)))
                        .foregroundColor(theme.color(NenTokenName.objectStrong))
                }
                .nenIdentifier("sweep.combinations")
            }
            NenStrategySettingGroups(groups: sweep.controls, change: setRow)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .nenIdentifier("sweep")
    }

    private func axisRow(_ axis: NenStrategySweepAxisRow) -> some View {
        HStack(spacing: theme.size(NenTokenName.gapSmall)) {
            NenControlView(control: NenControl.`switch`(value: axis.isEnabled)) { setRow(StrategySweepText.enabledRowPrefix + axis.input, $0) }
                .fixedSize()
            Text(axis.input)
                .font(.system(size: theme.size(NenTokenName.fontSizeBase)))
                .foregroundColor(theme.color(NenTokenName.objectPrimary))
                .frame(maxWidth: .infinity, alignment: .leading)
            field(sweep.fromLabel, value: axis.from, rowId: StrategySweepText.fromRowPrefix + axis.input)
            field(sweep.toLabel, value: axis.to, rowId: StrategySweepText.toRowPrefix + axis.input)
            field(sweep.stepLabel, value: axis.step, rowId: StrategySweepText.stepRowPrefix + axis.input)
            Text(axis.count.map { String($0) } ?? sweep.fixedLabel)
                .font(.system(size: theme.size(NenTokenName.fontSizeBase)))
                .foregroundColor(theme.color(NenTokenName.objectSecondary))
        }
        .nenIdentifier("sweep.axis." + axis.input)
    }

    private func field(_ label: String, value: Double?, rowId: String) -> some View {
        HStack(spacing: theme.size(NenTokenName.gapSmall)) {
            Text(label)
                .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
                .foregroundColor(theme.color(NenTokenName.objectSecondary))
            NenControlView(control: NenControl.number(nullable: true, value: value), numberOptions: NenNumberOptions(hasSteppers: false)) { setRow(rowId, $0) }
                .fixedSize(horizontal: true, vertical: false)
        }
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
            .foregroundColor(theme.color(NenTokenName.objectSecondary))
    }
}
