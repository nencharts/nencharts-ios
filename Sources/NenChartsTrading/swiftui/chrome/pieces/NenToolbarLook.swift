import SwiftUI

enum NenToolbarRole {
    case item
    case chip
    case symbol
}

extension NenTheme {
    func toolbarLook(_ role: NenToolbarRole, hasChevron: Bool = false) -> NenButtonLook {
        NenButtonLook(
            restyle: { base, selected, enabled in
                var style = base
                let background: String
                let foreground: String
                switch role {
                case .symbol:
                    background = NenTokenName.backgroundRaised
                    foreground = NenTokenName.objectStrong
                case .chip:
                    background = NenTokenName.backgroundClear
                    foreground = selected ? NenTokenName.backgroundInteractive : NenTokenName.objectSecondary
                case .item:
                    background = selected ? NenTokenName.backgroundSelected : NenTokenName.backgroundClear
                    foreground = selected ? NenTokenName.objectStrong : NenTokenName.objectPrimary
                }
                let paddingX = size(NenTokenName.toolbarButtonPaddingX)
                style.width = nil
                style.height = size(NenTokenName.toolbarButtonHeight)
                style.padding = EdgeInsets(top: 0, leading: paddingX, bottom: 0, trailing: paddingX)
                style.background = color(background)
                if enabled { style.foreground = color(foreground) }
                style.fontSize = size(NenTokenName.toolbarFontSize)
                style.gap = size(NenTokenName.gapSmall)
                if role == .symbol || (role == .chip && selected) { style.fontWeight = .semibold }
                return style
            },
            hasChevron: hasChevron
        )
    }
}
