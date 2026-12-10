import SwiftUI

private enum NoteEditorText {
    static let dialogId = "noteEditor"
    static let cancelId = "cancel"
    static let saveId = "save"
    static let footerSlot = "noteEditor.footer"
    static let fieldMinHeightRows: CGFloat = 4
}

/// The dialog that edits the note of a drawing.
@MainActor
public struct NenNoteEditor: View {
    private let chart: NenChartModel

    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenNoteEditorAction.kind) { (model: NenNoteEditorModel, store) in
            NenNoteEditorContent(model: model, store: store)
        }
    }
}

@MainActor
private struct NenNoteEditorContent: View {
    let model: NenNoteEditorModel
    let store: NenChromeStore<NenNoteEditorModel>
    @State private var text = ""
    @Environment(\.nenTheme) private var theme

    private var dialog: NenDialogModel {
        NenDialogModel(
            actions: [
                NenDialogAction(id: NoteEditorText.cancelId, label: model.cancelLabel),
                NenDialogAction(id: NoteEditorText.saveId, label: model.saveLabel, primary: true),
            ],
            id: NoteEditorText.dialogId,
            open: model.open,
            title: model.title
        )
    }

    var body: some View {
        NenDialog(model: dialog, act: { value in
            if (value as? String) == NoteEditorText.saveId {
                store.send(NenNoteEditorAction.save)
            } else {
                store.send(NenNoteEditorAction.cancel)
            }
        }) {
            VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapSmall)) {
                TextEditor(text: $text)
                    .frame(minHeight: theme.size(NenTokenName.fieldHeight) * NoteEditorText.fieldMinHeightRows)
                    .nenField(theme)
                    .overlay(alignment: .topLeading) {
                        if text.isEmpty {
                            Text(model.placeholder)
                                .foregroundColor(theme.color(NenTokenName.objectSecondary))
                                .padding(theme.size(NenTokenName.paddingX))
                                .allowsHitTesting(false)
                        }
                    }
                    .accessibilityLabel(model.title)
                NenSlotView(name: NoteEditorText.footerSlot)
            }
        }
        .onAppear { text = model.text }
        .onChange(of: text) { next in
            if next != model.text {
                store.send(NenNoteEditorAction.setText(text: next))
            }
        }
        .onChange(of: model.text) { next in
            if next != text {
                text = next
            }
        }
    }
}
