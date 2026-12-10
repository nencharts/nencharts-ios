import SwiftUI

private enum SettingsKey {
    static let tab = "tab"
}

struct NenSettingsHandlers {
    let press: (String) -> Void
    let selectTab: (String) -> Void
    let dismiss: () -> Void
    let change: (String, NenJSON) -> Void
}

@MainActor
struct NenSettingsDialog<Leading: View>: View {
    let dialog: NenDialogModel
    let sections: [NenSection]
    let slotName: String
    let handlers: NenSettingsHandlers
    private let leading: Leading
    @Environment(\.nenTheme) private var theme

    init(
        dialog: NenDialogModel,
        sections: [NenSection],
        slotName: String,
        handlers: NenSettingsHandlers,
        @ViewBuilder leading: () -> Leading
    ) {
        self.dialog = dialog
        self.sections = sections
        self.slotName = slotName
        self.handlers = handlers
        self.leading = leading()
    }

    var body: some View {
        NenDialog(model: dialog, act: { value in
            if let id = value as? String {
                handlers.press(id)
            } else if let fields = value as? [String: Any], let tab = fields[SettingsKey.tab] as? String {
                handlers.selectTab(tab)
            } else {
                handlers.dismiss()
            }
        }) {
            VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
                leading
                NenSettingsRows(sections: sections) { row, value in
                    handlers.change(row, NenJSON(any: value))
                }
                NenSlotView(name: slotName)
            }
        }
    }
}
