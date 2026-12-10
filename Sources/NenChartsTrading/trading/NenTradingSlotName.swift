/// The names of the places a host can add a view to in the Trading pieces.
public enum NenTradingSlotName {
    public static let pineInputsFooter = "pineInputs.footer"
    public static let resultsPanelHeader = "resultsPanel.header"
    public static let strategyTesterResults = "strategyTester.results"
    public static let scriptEditorFooter = "scriptEditor.footer"
    public static let splitViewOverlay = "splitView.overlay"

    /// The slot of the results panel tab `id`.
    public static func resultsPanelTab(_ id: String) -> String {
        "resultsPanel.tab.\(id)"
    }
}
