import SwiftUI

private enum StrategyCodeText {
    static let checkId = "check"
    static let checkIcon = "check"
}

/// The Code tab: the Pine editor of the shown strategy, with the status line and Check. The store tells the Strategy panel whether the text changed, so Save and run saves first.
@MainActor
struct NenStrategyCode: View {
    let chart: NenChartModel

    var body: some View {
        NenStoreView(chart: chart, kind: NenPineInputsAction.kind) { (model: NenPineInputsModel, store) in
            NenStrategyCodeContent(editor: model.editor, send: { store.send($0) })
        }
    }
}

@MainActor
struct NenStrategyCodeContent: View {
    let editor: NenScriptEditorModel
    let send: (NenPineInputsAction) -> Void
    @State private var source = ""
    @Environment(\.nenTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            if editor.isReadOnly {
                ScrollView([.vertical, .horizontal]) {
                    Text(editor.source)
                        .font(.system(size: theme.size(NenTokenName.fontSizeBase), design: .monospaced))
                        .foregroundColor(theme.color(NenTokenName.objectPrimary))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: .infinity)
                .nenField(theme)
                .accessibilityLabel(editor.labels.heading)
                .nenIdentifier("strategyCode.field")
            } else {
                TextEditor(text: $source)
                    .font(.system(size: theme.size(NenTokenName.fontSizeBase), design: .monospaced))
                    .foregroundColor(theme.color(NenTokenName.objectPrimary))
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                    .disabled(!editor.open || editor.busy)
                    .frame(maxHeight: .infinity)
                    .nenField(theme)
                    .accessibilityLabel(editor.labels.heading)
                    .nenIdentifier("strategyCode.field")
            }
            HStack(spacing: theme.size(NenTokenName.gapBase)) {
                status
                Spacer(minLength: 0)
                Text(editor.labels.language)
                    .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
                    .foregroundColor(theme.color(NenTokenName.objectSecondary))
                if !editor.isReadOnly {
                    NenButton(
                        model: NenButtons.model(
                            id: StrategyCodeText.checkId, label: editor.labels.check, variant: .plain,
                            state: NenItemState(active: false, disabled: editor.busy || !editor.open)
                        ),
                        act: { _ in send(NenPineInputsAction.checkScript) }
                    )
                }
            }
        }
        .onAppear { source = editor.source }
        .onChange(of: editor.source) { next in
            if next != source {
                source = next
            }
        }
        .onChange(of: source) { next in
            if next != editor.source {
                send(NenPineInputsAction.editSource(source: next))
            }
        }
        .nenIdentifier("strategyCode")
    }

    @ViewBuilder
    private var status: some View {
        if let error = editor.errors.first {
            note("\(error.line):\(error.col) \(error.message)", color: theme.color(NenTradingTokenName.danger))
        } else if let message = editor.message, !message.isEmpty {
            note(message, color: theme.color(NenTradingTokenName.danger))
        } else if editor.isDirty {
            NenBadge(editor.labels.unsaved, tone: .warning)
                .nenIdentifier("strategyCode.status")
        } else if let statusLine = editor.statusLine {
            HStack(spacing: theme.size(NenTokenName.gapSmall)) {
                NenIcon(StrategyCodeText.checkIcon, size: theme.size(NenTokenName.iconSize))
                    .foregroundColor(theme.color(NenTradingTokenName.positive))
                note(statusLine, color: theme.color(NenTokenName.objectSecondary))
            }
        }
    }

    private func note(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
            .foregroundColor(color)
            .lineLimit(2)
            .nenIdentifier("strategyCode.status")
    }
}
