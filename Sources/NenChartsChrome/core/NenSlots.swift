import SwiftUI

/// The names of the places a host can add a view to.
public enum NenSlotName {
    public static let chartSettingsEnd = "chartSettings.end"
    public static let drawingSettingsEnd = "drawingSettings.end"
    public static let drawingBarEnd = "drawingBar.end"
    public static let drawingToolbarEnd = "drawingToolbar.end"
    public static let noteEditorFooter = "noteEditor.footer"
    public static let pineInputsFooter = "pineInputs.footer"
    public static let resultsPanelHeader = "resultsPanel.header"
    public static let strategyTesterResults = "strategyTester.results"

    /// The slot of the results panel tab `id`.
    public static func resultsPanelTab(_ id: String) -> String {
        "resultsPanel.tab.\(id)"
    }
}

/// Host views by slot name.
public struct NenSlots {
    private var builders: [String: () -> AnyView] = [:]

    public init() {}

    /// Sets the view for the slot `name`.
    public subscript(name: String) -> (() -> AnyView)? {
        get { builders[name] }
        set { builders[name] = newValue }
    }
}

private struct NenSlotsKey: EnvironmentKey {
    static let defaultValue = NenSlots()
}

extension EnvironmentValues {
    /// The host views that fill chrome slots.
    public var nenSlots: NenSlots {
        get { self[NenSlotsKey.self] }
        set { self[NenSlotsKey.self] = newValue }
    }
}

extension View {
    /// Fills the chrome slots that `slots` sets, for this view and its descendants.
    public func nenSlots(_ slots: NenSlots) -> some View {
        environment(\.nenSlots, slots)
    }
}
