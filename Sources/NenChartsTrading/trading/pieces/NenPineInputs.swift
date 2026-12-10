import SwiftUI

private enum PineInputsText {
    static let dialogId = "pineInputs"
    static let closeId = "close"
    static let saveId = "save"
    static let closeLabel = "Close"
    static let saveLabel = "Save"
}

/// The dialog that edits the inputs of a Pine indicator, with a note under the dialog's rows for each input that has an error or help text, and the host's `pineInputs.footer` slot.
@MainActor
public struct NenPineInputs: View {
    private let chart: NenChartModel

    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenPineInputsAction.kind) { (model: NenPineInputsModel, store) in
            NenPineInputsContent(model: model, send: { store.send($0) })
        }
    }
}

@MainActor
struct NenPineInputsContent: View {
    let model: NenPineInputsModel
    let send: (NenPineInputsAction) -> Void
    @Environment(\.nenTheme) private var theme

    private var dialog: NenDialogModel {
        NenDialogModel(
            actions: [
                NenDialogAction(id: PineInputsText.closeId, label: PineInputsText.closeLabel),
                NenDialogAction(id: PineInputsText.saveId, label: PineInputsText.saveLabel, primary: true),
            ],
            id: PineInputsText.dialogId,
            open: model.isOpen,
            title: model.title
        )
    }

    var body: some View {
        NenSettingsDialog(
            dialog: dialog,
            sections: model.sections,
            slotName: NenTradingSlotName.pineInputsFooter,
            handlers: NenSettingsHandlers(
                press: { id in
                    send(id == PineInputsText.saveId ? NenPineInputsAction.save : NenPineInputsAction.cancel)
                },
                selectTab: { _ in },
                dismiss: { send(NenPineInputsAction.cancel) },
                change: { send(NenPineInputsAction.change(row: $0, value: $1)) }
            )
        ) {
            notes
        }
        .nenIdentifier("pineInputs")
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapSmall)) {
            if let error = model.error {
                note(error, color: theme.color(NenTradingTokenName.backgroundInteractive))
            }
            ForEach(model.fields, id: \.row) { field in
                if let error = field.error {
                    note(label(of: field.row) + ": " + error, color: theme.color(NenTradingTokenName.backgroundInteractive))
                }
                if let help = field.help {
                    note(label(of: field.row) + ": " + help, color: theme.color(NenTokenName.objectSecondary))
                }
            }
        }
    }

    private func label(of rowId: String) -> String {
        model.sections.flatMap { $0.rows }.first { $0.id == rowId }?.label ?? rowId
    }

    private func note(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
            .foregroundColor(color)
    }
}
