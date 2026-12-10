/// A Trading chrome piece `NenTradingChrome` and `NenTradingLayoutChrome` can show or hide.
public enum NenTradingPiece: String, CaseIterable, Hashable {
    case strategyTester
    case resultsPanel
    case pineInputs
    case scriptEditor
    case splitView

    /// Every piece, which is what the Trading chrome shows by default.
    public static let all = Set(NenTradingPiece.allCases)
}
