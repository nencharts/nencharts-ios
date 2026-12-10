import SwiftUI

/// The loading or failed notice over the main pane, placed in chart coordinates. It takes no touches.
@MainActor
public struct NenLoadingView: View {
    private let chart: NenChartModel

    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: .loadingView) { (model: NenLoadingViewModel, _) in
            NenLoadingViewContent(model: model)
        }
    }
}

@MainActor
private struct NenLoadingViewContent: View {
    let model: NenLoadingViewModel
    @Environment(\.nenTheme) private var theme

    var body: some View {
        ZStack(alignment: .topLeading) {
            if model.visible {
                NenOverridable(\.loadingView, model: model, act: { _ in }) {
                    card
                }
                .frame(width: model.width, height: model.height)
                .offset(x: model.left, y: model.top)
                .allowsHitTesting(false)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(model.label)
                .accessibilityAddTraits(.updatesFrequently)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .allowsHitTesting(false)
    }

    private var card: some View {
        VStack(spacing: theme.size(NenTokenName.gapBase)) {
            if !model.isFailed {
                ProgressView()
            }
            Text(model.label)
                .font(.system(size: theme.size(NenTokenName.fontSizeBase)))
                .foregroundColor(theme.color(NenTokenName.objectSecondary))
        }
        .padding(theme.size(NenTokenName.paddingX))
        .background(theme.color(NenTokenName.backgroundSurface))
        .clipShape(RoundedRectangle(cornerRadius: theme.size(NenTokenName.radiusBase)))
        .overlay(
            RoundedRectangle(cornerRadius: theme.size(NenTokenName.radiusBase))
                .stroke(theme.color(NenTokenName.border), lineWidth: theme.size(NenTokenName.borderWidth))
        )
    }
}
