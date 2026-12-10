import Foundation

private enum ChartPresetKey {
    static let legend = "legend"
    static let showCore = "showCore"
}

extension NenChartModel {
    /// Sets the chart styles that match `mode` as the lowest style layer, under the host's styles. With `hidesCoreLegend` the layer also turns the chart's own legend off.
    func applyChartPreset(for mode: NenMode, hidesCoreLegend: Bool) throws {
        let preset = mode == .light ? NenChartStyles.light : NenChartStyles.dark
        guard hidesCoreLegend,
              var styles = (try? JSONSerialization.jsonObject(with: Data(preset.utf8))) as? [String: Any]
        else { return try setPresetStyles(preset) }
        var legend = styles[ChartPresetKey.legend] as? [String: Any] ?? [:]
        legend[ChartPresetKey.showCore] = false
        styles[ChartPresetKey.legend] = legend
        let data = try JSONSerialization.data(withJSONObject: styles)
        try setPresetStyles(String(decoding: data, as: UTF8.self))
    }
}
