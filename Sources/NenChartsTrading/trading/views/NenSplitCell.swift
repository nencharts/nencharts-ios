import SwiftUI

private enum CellText {
    static let splitRightId = "splitRight"
    static let splitDownId = "splitDown"
    static let closeId = "close"
    static let splitRightLabel = "Split right"
    static let splitDownLabel = "Split down"
    static let closeLabel = "Close"
}

struct NenSplitCell<Content: View>: View {
    let cell: NenCellView
    let layout: NenLayoutModel
    let act: (NenLayoutAction) -> Void
    let content: Content
    @Environment(\.nenTheme) private var theme

    private var isSeveral: Bool { layout.hasSeveralCells }

    var body: some View {
        ZStack(alignment: .topLeading) {
            content
                .background(
                    NenTouchDownObserver {
                        if !cell.active {
                            act(.activateCell(cellId: cell.id))
                        }
                    }
                )
            if isSeveral && cell.active {
                Rectangle()
                    .strokeBorder(theme.color(NenTradingTokenName.backgroundInteractive), lineWidth: theme.size(NenTokenName.focusRingWidth))
                    .allowsHitTesting(false)
            }
            if isSeveral {
                badge
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                    .padding(theme.size(NenTokenName.gapBase))
                    .allowsHitTesting(false)
            }
            if isSeveral && layout.isMultiChartGranted {
                actions
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(theme.size(NenTokenName.gapBase))
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(cell.active ? .isSelected : [])
        .nenIdentifier("splitView.cell." + cell.id)
    }

    private var badge: some View {
        let isActive = cell.active
        return Text(String(cell.number))
            .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
            .foregroundColor(theme.color(isActive ? NenTradingTokenName.objectOnInteractive : NenTokenName.objectSecondary))
            .frame(minWidth: theme.size(NenTokenName.iconSize), minHeight: theme.size(NenTokenName.iconSize))
            .background(theme.color(isActive ? NenTradingTokenName.backgroundInteractive : NenTokenName.backgroundSurface))
            .clipShape(RoundedRectangle(cornerRadius: theme.size(NenTokenName.radiusSmall)))
            .overlay(
                RoundedRectangle(cornerRadius: theme.size(NenTokenName.radiusSmall))
                    .stroke(
                        theme.color(isActive ? NenTradingTokenName.backgroundInteractive : NenTokenName.border),
                        lineWidth: theme.size(NenTokenName.borderWidth)
                    )
            )
    }

    private var actions: some View {
        HStack(spacing: theme.size(NenTokenName.gapSmall)) {
            if layout.canSplit {
                actionButton(id: CellText.splitRightId, label: CellText.splitRightLabel) {
                    act(.splitCell(cellId: cell.id, side: .right))
                }
                actionButton(id: CellText.splitDownId, label: CellText.splitDownLabel) {
                    act(.splitCell(cellId: cell.id, side: .bottom))
                }
            }
            actionButton(id: CellText.closeId, label: CellText.closeLabel) {
                act(.closeCell(cellId: cell.id))
            }
        }
        .background(theme.color(NenTokenName.backgroundSurface))
        .clipShape(RoundedRectangle(cornerRadius: theme.size(NenTokenName.radiusSmall)))
    }

    private func actionButton(id: String, label: String, press: @escaping () -> Void) -> some View {
        NenButton(model: NenButtons.model(id: id, label: label, icon: id, variant: .icon), act: { _ in press() })
    }
}
