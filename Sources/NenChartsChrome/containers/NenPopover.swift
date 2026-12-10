import SwiftUI

/// Draws a popover for `model` around `content`, and sends `false` to `act` when the popover is dismissed.
///
/// The anchor of the model is in the coordinate space of the area the popover fills.
public struct NenPopover: View {
    public let model: Any
    public let act: (Any) -> Void
    private let content: AnyView

    public init(model: Any, act: @escaping (Any) -> Void) {
        self.model = model
        self.act = act
        self.content = AnyView(EmptyView())
    }

    public init<Content: View>(model: NenPopoverModel, act: @escaping (Any) -> Void, @ViewBuilder content: () -> Content) {
        self.model = model
        self.act = act
        self.content = AnyView(content())
    }

    public var body: some View {
        if let popover = model as? NenPopoverModel {
            NenOverridable(\.popover, model: popover, act: act) {
                NenPopoverContent(model: popover, act: act, content: content)
            }
        }
    }
}

private struct NenPopoverContent: View {
    let model: NenPopoverModel
    let act: (Any) -> Void
    let content: AnyView

    @Environment(\.nenTheme) private var theme

    private static let dismiss = false

    var body: some View {
        if model.open {
            NenFloatingPanel(anchor: model.anchor, placement: model.placement, dismiss: { act(Self.dismiss) }) {
                content
                    .nenSurface(NenSpec(kind: "popover", theme: theme).style("container"))
                    .nenIdentifier("popover")
            }
        }
    }
}
