import SwiftUI

/// What a host component receives: the model, the action to run and the built-in view to reuse.
public struct NenControlContext<Model> {
    /// The model to draw.
    public let model: Model
    /// Sends a value as the control's new value.
    public let act: (Any) -> Void
    /// The built-in view for `model`.
    public let defaults: AnyView

    public init(model: Model, act: @escaping (Any) -> Void, defaults: AnyView) {
        self.model = model
        self.act = act
        self.defaults = defaults
    }
}

/// A host view that replaces a built-in one.
public typealias NenComponentBuilder = (NenControlContext<Any>) -> AnyView

/// Host views by kind; a nil kind keeps the built-in.
public struct NenComponents {
    public var switchControl: NenComponentBuilder?
    public var color: NenComponentBuilder?
    public var select: NenComponentBuilder?
    public var number: NenComponentBuilder?
    public var slider: NenComponentBuilder?
    public var lineStyle: NenComponentBuilder?
    public var text: NenComponentBuilder?
    public var timeRanges: NenComponentBuilder?
    public var level: NenComponentBuilder?
    public var intervalRange: NenComponentBuilder?
    public var table: NenComponentBuilder?
    public var button: NenComponentBuilder?
    public var menu: NenComponentBuilder?
    public var popover: NenComponentBuilder?
    public var dialog: NenComponentBuilder?
    /// Replaces the loading view's card; its context carries the `NenLoadingViewModel`, and `act` does nothing.
    public var loadingView: NenComponentBuilder?

    public init() {}
}

private struct NenComponentsKey: EnvironmentKey {
    static let defaultValue = NenComponents()
}

extension EnvironmentValues {
    /// The host views that replace built-in chrome components.
    public var nenComponents: NenComponents {
        get { self[NenComponentsKey.self] }
        set { self[NenComponentsKey.self] = newValue }
    }
}

extension View {
    /// Replaces the built-in chrome components that `components` sets, for this view and its descendants.
    public func nenComponents(_ components: NenComponents) -> some View {
        environment(\.nenComponents, components)
    }
}
