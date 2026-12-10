import SwiftUI

private enum LegendText {
    static let changeEvent = "legendChange"
}

private struct LegendValue: Decodable {
    let key: String
    let text: String
    let color: String?
}

private struct LegendRow: Decodable {
    let name: String
    let sourceId: String
    let values: [LegendValue]
}

private struct LegendStream: Decodable {
    let rows: [LegendRow]
}

/// The chart's legend rows: the main series and each indicator with the values at the hovered bar. It turns the legend stream on while it is shown.
@MainActor
public struct NenLegend: View {
    private let chart: NenChartModel
    @State private var rows: [LegendRow] = []
    @Environment(\.nenTheme) private var theme

    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapSmall)) {
            ForEach(rows, id: \.sourceId) { row in
                HStack(spacing: theme.size(NenTokenName.gapSmall)) {
                    Text(row.name)
                    ForEach(row.values, id: \.key) { value in
                        Text(value.text).foregroundColor(value.color.flatMap(NenCssColor.parse) ?? theme.color(NenTokenName.objectPrimary))
                    }
                }
            }
        }
        .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
        .foregroundColor(theme.color(NenTokenName.objectPrimary))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .allowsHitTesting(false)
        .onAppear { try? chart.setLegendStream(isOn: true) }
        .onDisappear { try? chart.setLegendStream(isOn: false) }
        .onReceive(chart.pump.events.filter { $0.name == LegendText.changeEvent }) { event in
            if let stream = try? JSONDecoder().decode(LegendStream.self, from: Data(event.payloadJson.utf8)) {
                rows = stream.rows
            }
        }
    }
}
