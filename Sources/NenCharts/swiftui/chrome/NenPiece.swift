/// A chrome piece `NenChartChrome` can show or hide.
public enum NenPiece: String, CaseIterable, Hashable {
    case toolbar
    case symbolPicker
    case chartContentsDialog
    case drawingBar
    case drawingToolbar
    case contextMenu
    case crosshairMenu
    case noteEditor
    case scrollButton
    case loadingView
    case chartSettings
    case drawingSettings
    case legend

    /// Every piece, which is what `NenChartChrome` shows by default.
    public static let all = Set(NenPiece.allCases)
}
