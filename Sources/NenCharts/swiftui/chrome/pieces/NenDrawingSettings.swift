import SwiftUI

private enum DrawingSettingsText {
    static let endSlot = "drawingSettings.end"
    static let okId = "ok"
}

/// The settings dialog of one drawing.
@MainActor
public struct NenDrawingSettings: View {
    private let chart: NenChartModel

    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenDrawingSettingsAction.kind) { (model: NenDrawingSettingsModel, store) in
            NenSettingsDialog(
                dialog: model.dialog,
                sections: model.sections,
                slotName: DrawingSettingsText.endSlot,
                handlers: NenSettingsHandlers(
                    press: { id in
                        store.send(id == DrawingSettingsText.okId ? NenDrawingSettingsAction.ok : NenDrawingSettingsAction.cancel)
                    },
                    selectTab: { store.send(NenDrawingSettingsAction.selectTab(tab: $0)) },
                    dismiss: { store.send(NenDrawingSettingsAction.cancel) },
                    change: { store.send(NenDrawingSettingsAction.change(row: $0, value: $1)) }
                )
            ) {
                EmptyView()
            }
        }
    }
}
