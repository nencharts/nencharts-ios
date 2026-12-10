import SwiftUI

private enum HeatmapText {
    static let xAxis = "X"
    static let yAxis = "Y"
}

/// Draws a heatmap of one metric over two swept inputs: a chip row per axis to pick the input, the cells coloured by signed intensity, the axis labels and the two ends of the colour scale.
@MainActor
public struct NenHeatmap: View {
    private let model: NenHeatmapModel
    private let setX: (String) -> Void
    private let setY: (String) -> Void
    @Environment(\.nenTheme) private var theme

    /// - Parameters:
    ///   - model: The heatmap to draw.
    ///   - setX: Called with the input a chip of the horizontal axis picked.
    ///   - setY: Called with the input a chip of the vertical axis picked.
    public init(model: NenHeatmapModel, setX: @escaping (String) -> Void = { _ in }, setY: @escaping (String) -> Void = { _ in }) {
        self.model = model
        self.setX = setX
        self.setY = setY
    }

    private var cellSize: CGFloat { theme.size(NenTradingTokenName.controlHeightSmall) }
    private var axisWidth: CGFloat { theme.size(NenTradingTokenName.fieldWidthNumber) }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            chips(HeatmapText.xAxis, selected: model.xName, pick: setX)
            chips(HeatmapText.yAxis, selected: model.yName, pick: setY)
            ScrollView(.horizontal, showsIndicators: false) {
                grid
            }
            legend
        }
        .nenIdentifier("heatmap")
    }

    private func chips(_ axis: String, selected: String, pick: @escaping (String) -> Void) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: theme.size(NenTokenName.gapBase)) {
                Text(axis).foregroundColor(theme.color(NenTokenName.objectSecondary))
                ForEach(model.inputNames, id: \.self) { name in
                    NenButton(
                        model: NenButtons.model(
                            id: name, label: name, variant: name == selected ? .primary : .secondary,
                            state: NenItemState(active: name == selected, disabled: false)
                        ),
                        act: { _ in pick(name) }
                    )
                }
            }
        }
    }

    private var grid: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(model.cells.enumerated()), id: \.offset) { y, row in
                HStack(spacing: 0) {
                    label(model.yLabels[safe: y]).frame(width: axisWidth, alignment: .leading)
                    ForEach(Array(row.enumerated()), id: \.offset) { _, cell in
                        cellView(cell)
                    }
                }
            }
            HStack(spacing: 0) {
                Spacer().frame(width: axisWidth)
                ForEach(Array(model.xLabels.enumerated()), id: \.offset) { _, axisLabel in
                    label(axisLabel).frame(width: cellSize, alignment: .leading)
                }
            }
        }
    }

    private func label(_ axisLabel: NenAxisLabel?) -> some View {
        Text(axisLabel?.shown == true ? axisLabel?.text ?? "" : "")
            .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
            .foregroundColor(theme.color(NenTokenName.objectSecondary))
            .lineLimit(1)
    }

    private func cellView(_ cell: NenHeatmapCell) -> some View {
        let border = theme.color(NenTokenName.border)
        let isValue = cell.kind == .value
        let tone: NenCellTone? = cell.intensity == 0 ? nil : (cell.intensity > 0 ? .up : .down)
        return ZStack {
            Rectangle().fill(isValue ? border : theme.color(NenTokenName.backgroundSurface))
            if isValue, let toneColor = theme.color(of: tone) {
                Rectangle().fill(toneColor.opacity(min(NenTradingMetric.fullIntensity, abs(cell.intensity))))
            }
            if cell.kind == .untried {
                Rectangle().strokeBorder(
                    theme.color(NenTokenName.objectSecondary),
                    style: StrokeStyle(lineWidth: theme.size(NenTokenName.borderWidth), dash: [theme.size(NenTokenName.gapSmall)])
                )
            }
        }
        .frame(width: cellSize, height: cellSize)
        .opacity(cell.isRanked ? NenTradingMetric.fullOpacity : NenTradingMetric.unrankedOpacity)
        .accessibilityElement()
        .accessibilityLabel(cell.tooltip)
    }

    private var legend: some View {
        HStack(spacing: theme.size(NenTokenName.gapBase)) {
            Text(model.metricLabel).foregroundColor(theme.color(NenTokenName.objectSecondary))
            Text(model.minText).foregroundColor(theme.color(NenTradingTokenName.negative))
            Text(model.maxText).foregroundColor(theme.color(NenTradingTokenName.positive))
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
