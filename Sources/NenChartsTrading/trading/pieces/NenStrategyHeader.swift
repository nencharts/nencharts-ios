import SwiftUI

private enum StrategyHeaderText {
    static let moreId = "more"
    static let deleteId = "delete"
    static let closeId = "close"
}

/// The header of the Strategy panel while a strategy shows: the picker with the byline, the run button with Cancel while a run goes, the More menu with Delete, and Close.
@MainActor
struct NenStrategyHeader: View {
    let header: NenStrategyHeaderModel
    let closeLabel: String
    let setPickerOpen: (Bool) -> Void
    let press: (String) -> Void
    let askDelete: () -> Void
    let close: () -> Void
    @State private var isMoreOpen = false
    @Environment(\.nenTheme) private var theme

    private var spec: NenSpec { NenSpec(kind: "sidePanel", theme: theme) }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapSmall)) {
            HStack(spacing: spec.style("header").gap) {
                VStack(alignment: .leading, spacing: 0) {
                    picker
                    if let byline = header.byline {
                        Text(byline).nenText(spec.style("subtitle"))
                    }
                }
                Spacer(minLength: 0)
                NenButton(model: header.runButton, act: { _ in press(header.runButton.id) })
                if let cancel = header.cancelButton {
                    NenButton(model: cancel, act: { _ in press(cancel.id) })
                }
                if header.canDelete {
                    NenButton(
                        model: NenButtons.model(id: StrategyHeaderText.moreId, label: header.moreLabel, icon: StrategyHeaderText.moreId, variant: .icon),
                        act: { _ in isMoreOpen.toggle() }
                    )
                }
                NenButton(
                    model: NenButtons.model(id: StrategyHeaderText.closeId, label: closeLabel, icon: StrategyHeaderText.closeId, variant: .icon),
                    act: { _ in close() }
                )
            }
            if isMoreOpen && header.canDelete {
                NenButton(
                    model: NenButtons.model(id: StrategyHeaderText.deleteId, label: header.deleteLabel, variant: .plain),
                    act: { _ in
                        isMoreOpen = false
                        askDelete()
                    }
                )
            }
        }
        .nenSurface(spec.style("header"))
        .nenIdentifier("strategyHeader")
    }

    private var picker: some View {
        Button {
            setPickerOpen(!header.isPickerOpen)
        } label: {
            HStack(spacing: spec.style("picker").gap) {
                Text(header.label).lineLimit(1)
                NenIcon("chevronDown", size: theme.size(NenTokenName.chevronSize))
            }
        }
        .buttonStyle(NenPressStyle(spec: spec, part: "picker"))
        .accessibilityLabel(header.label)
        .accessibilityAddTraits(header.isPickerOpen ? .isSelected : [])
        .nenIdentifier("strategyHeader.picker")
    }
}
