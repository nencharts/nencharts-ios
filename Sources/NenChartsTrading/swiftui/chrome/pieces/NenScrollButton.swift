import SwiftUI

private enum ScrollButtonText {
    static let buttonId = "scrollToLatest"
    static let icon = "scrollToTop"
}

/// The button that scrolls back to the latest bar, placed in chart coordinates.
@MainActor
public struct NenScrollButton: View {
    private let chart: NenChartModel

    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenScrollButtonAction.kind) { (model: NenScrollButtonModel, store) in
            NenScrollButtonContent(model: model, store: store)
        }
    }
}

@MainActor
private struct NenScrollButtonContent: View {
    let model: NenScrollButtonModel
    let store: NenChromeStore<NenScrollButtonModel>
    @Environment(\.nenTheme) private var theme

    var body: some View {
        ZStack(alignment: .topLeading) {
            if model.visible {
                NenButton(
                    model: NenButtons.model(id: ScrollButtonText.buttonId, label: model.label, icon: ScrollButtonText.icon, variant: .icon),
                    act: { _ in store.send(NenScrollButtonAction.press) }
                )
                .frame(width: model.size, height: model.size)
                .background(theme.color(NenTokenName.backgroundSurface))
                .clipShape(Circle())
                .overlay(Circle().stroke(theme.color(NenTokenName.border), lineWidth: theme.size(NenTokenName.borderWidth)))
                .allowsHitTesting(!model.passThrough)
                .offset(x: model.left, y: model.top)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
