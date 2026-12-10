import SwiftUI

/// Draws `content`, or the host's view when the components set the builder at `builder`.
public struct NenOverridable<Model, Content: View>: View {
    let builder: KeyPath<NenComponents, NenComponentBuilder?>
    let model: Model
    let act: (Any) -> Void
    let content: Content

    @Environment(\.nenComponents) private var components

    /// Wraps `content` as the built-in view for `model`.
    public init(
        _ builder: KeyPath<NenComponents, NenComponentBuilder?>,
        model: Model,
        act: @escaping (Any) -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.builder = builder
        self.model = model
        self.act = act
        self.content = content()
    }

    public var body: some View {
        if let build = components[keyPath: builder] {
            build(NenControlContext<Any>(model: model, act: act, defaults: AnyView(content)))
        } else {
            content
        }
    }
}
