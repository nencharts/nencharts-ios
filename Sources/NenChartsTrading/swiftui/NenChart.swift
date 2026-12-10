import SwiftUI

/// A SwiftUI view that draws the chart held by a `NenChartModel`.
public struct NenChart: UIViewRepresentable {
    @ObservedObject private var model: NenChartModel

    /// Creates a view for `model`. The model must outlive the view.
    public init(model: NenChartModel) {
        self.model = model
    }

    public func makeUIView(context: Context) -> NenChartView {
        let view = NenChartView(frame: .zero)
        view.chartId = model.chartId
        return view
    }

    public func updateUIView(_ uiView: NenChartView, context: Context) {
        uiView.chartId = model.chartId
    }

    public static func dismantleUIView(_ uiView: NenChartView, coordinator: ()) {
        uiView.reset()
    }
}
