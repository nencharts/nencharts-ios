import SwiftUI

private enum ScriptEditorText {
    static let dialogId = "scriptEditor"
    static let checkId = "check"
    static let saveId = "save"
    static let removeId = "remove"
    static let closeId = "close"
    static let changedDialogId = "scriptChanged"
    static let reloadId = "reload"
    static let replaceId = "replace"
    static let reloadLabel = "Reload"
    static let replaceLabel = "Replace"
    static let checkLabel = "Check"
    static let saveLabel = "Save"
    static let removeLabel = "Remove"
    static let closeLabel = "Close"
    static let strategyTitle = "Custom strategy"
    static let indicatorTitle = "Custom indicator"
}

private enum ScriptEditorMetric {
    static let heightShare: CGFloat = 0.5
}

/// The dialog that edits the source of a custom Pine strategy or indicator, with Check, Remove, Close and Save, the errors a check found and the host's `scriptEditor.footer` slot.
@MainActor
public struct NenScriptEditor: View {
    private let chart: NenChartModel
    private let isStrategyInTester: Bool

    public init(chart: NenChartModel) {
        self.chart = chart
        self.isStrategyInTester = false
    }

    init(chart: NenChartModel, isStrategyInTester: Bool) {
        self.chart = chart
        self.isStrategyInTester = isStrategyInTester
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenPineInputsAction.kind) { (model: NenPineInputsModel, store) in
            NenScriptEditorContent(editor: model.editor, isStrategyInTester: isStrategyInTester, send: { store.send($0) })
        }
    }
}

@MainActor
struct NenScriptEditorContent: View {
    let editor: NenScriptEditorModel
    var isStrategyInTester = false
    let send: (NenPineInputsAction) -> Void
    @State private var source = ""
    @Environment(\.nenTheme) private var theme

    private var title: String {
        switch editor.kind {
        case .strategy: return ScriptEditorText.strategyTitle
        case .indicator: return ScriptEditorText.indicatorTitle
        case nil: return ""
        }
    }

    private var dialog: NenDialogModel {
        var actions = [NenDialogAction(disabled: editor.busy, id: ScriptEditorText.checkId, label: ScriptEditorText.checkLabel)]
        if editor.isSaved {
            actions.append(NenDialogAction(disabled: editor.busy, id: ScriptEditorText.removeId, label: ScriptEditorText.removeLabel))
        }
        actions.append(NenDialogAction(disabled: editor.busy, id: ScriptEditorText.closeId, label: ScriptEditorText.closeLabel))
        actions.append(NenDialogAction(disabled: editor.busy, id: ScriptEditorText.saveId, label: ScriptEditorText.saveLabel, primary: true))
        return NenDialogModel(actions: actions, id: ScriptEditorText.dialogId, open: editor.open && !(isStrategyInTester && editor.kind == .strategy), title: title)
    }

    private var changedDialog: NenDialogModel {
        NenDialogModel(
            actions: [
                NenDialogAction(id: ScriptEditorText.reloadId, label: ScriptEditorText.reloadLabel),
                NenDialogAction(id: ScriptEditorText.replaceId, label: ScriptEditorText.replaceLabel, primary: true),
            ],
            id: ScriptEditorText.changedDialogId,
            open: editor.isChanged,
            size: .small,
            title: editor.message ?? ""
        )
    }

    var body: some View {
        ZStack {
            editorDialog
            NenDialog(model: changedDialog, act: pressChanged) {
                Text(editor.changedBody ?? "")
                    .font(.system(size: theme.size(NenTokenName.fontSizeBase)))
                    .foregroundColor(theme.color(NenTokenName.objectPrimary))
            }
        }
    }

    private var editorDialog: some View {
        NenDialog(model: dialog, act: press) {
            VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
                field
                if !editor.errors.isEmpty {
                    errors
                } else if !editor.isChanged, let message = editor.message, !message.isEmpty {
                    notice(message)
                }
                NenSlotView(name: NenTradingSlotName.scriptEditorFooter)
            }
        }
        .onAppear { source = editor.source }
        .onChange(of: editor.source) { next in
            if next != source {
                source = next
            }
        }
    }

    private var field: some View {
        TextEditor(text: $source)
            .font(.system(size: theme.size(NenTokenName.fontSizeBase), design: .monospaced))
            .foregroundColor(theme.color(NenTokenName.objectPrimary))
            .textInputAutocapitalization(.never)
            .disableAutocorrection(true)
            .frame(minHeight: theme.size(NenTradingTokenName.dialogMaxHeight) * ScriptEditorMetric.heightShare)
            .nenField(theme)
            .accessibilityLabel(title)
            .nenIdentifier("scriptEditor.field")
            .onChange(of: source) { next in
                if next != editor.source {
                    send(NenPineInputsAction.editSource(source: next))
                }
            }
    }

    private var errors: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapSmall)) {
            ForEach(Array(editor.errors.enumerated()), id: \.offset) { _, error in
                notice("\(error.line):\(error.col) \(error.message)")
            }
        }
        .nenIdentifier("scriptEditor.errors")
    }

    private func notice(_ text: String) -> some View {
        Text(text)
            .font(.system(size: theme.size(NenTokenName.fontSizeBase)))
            .foregroundColor(theme.color(NenTradingTokenName.backgroundInteractive))
    }

    private func press(_ value: Any) {
        switch value as? String {
        case ScriptEditorText.checkId: send(NenPineInputsAction.checkScript)
        case ScriptEditorText.saveId: send(NenPineInputsAction.saveScript(clock: NenHostClock.current()))
        case ScriptEditorText.removeId: send(NenPineInputsAction.removeScript)
        default: send(NenPineInputsAction.closeScript)
        }
    }

    private func pressChanged(_ value: Any) {
        switch value as? String {
        case ScriptEditorText.reloadId: send(NenPineInputsAction.reloadScript)
        case ScriptEditorText.replaceId: send(NenPineInputsAction.replaceScript)
        default: send(NenPineInputsAction.dismissChanged)
        }
    }
}
