import SwiftUI

extension NenMenuModel {
    func movedBy(_ origin: CGPoint) -> NenMenuModel {
        NenMenuModel(
            anchor: anchor.map { NenAnchorRect(height: $0.height, width: $0.width, x: $0.x + origin.x, y: $0.y + origin.y) },
            id: id,
            items: items,
            open: open,
            placement: placement
        )
    }
}

/// The context menu of the chart and of drawings.
@MainActor
public struct NenContextMenu: View {
    private let chart: NenChartModel
    private let origin: CGPoint

    /// - Parameters:
    ///   - chart: The chart that owns the store.
    ///   - origin: The chart view's top-left corner in window coordinates; the store anchors the menu in chart coordinates.
    public init(chart: NenChartModel, origin: CGPoint) {
        self.chart = chart
        self.origin = origin
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenContextMenuAction.kind) { (model: NenContextMenuModel, store) in
            NenMenu(model: model.menu.movedBy(origin), act: { value in
                if let id = value as? String {
                    store.send(NenContextMenuAction.pick(id: id))
                } else {
                    store.send(NenContextMenuAction.dismiss)
                }
            })
        }
    }
}

/// The menu shown at the crosshair.
@MainActor
public struct NenCrosshairMenu: View {
    private let chart: NenChartModel
    private let origin: CGPoint

    /// - Parameters:
    ///   - chart: The chart that owns the store.
    ///   - origin: The chart view's top-left corner in window coordinates; the store anchors the menu in chart coordinates.
    public init(chart: NenChartModel, origin: CGPoint) {
        self.chart = chart
        self.origin = origin
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenCrosshairMenuAction.kind) { (model: NenCrosshairMenuModel, store) in
            NenMenu(model: model.menu.movedBy(origin), act: { value in
                if let id = value as? String {
                    store.send(NenCrosshairMenuAction.pick(id: id))
                } else {
                    store.send(NenCrosshairMenuAction.dismiss)
                }
            })
        }
    }
}
