import SwiftUI

enum NenTokenName {
    static let backgroundSurface = "background-surface"
    static let backgroundRaised = "background-raised"
    static let backgroundField = "background-field"
    static let backgroundClear = "background-clear"
    static let backgroundInteractive = "background-interactive"
    static let backgroundSelected = "background-selected"
    static let objectPrimary = "object-primary"
    static let objectStrong = "object-strong"
    static let objectSecondary = "object-secondary"
    static let objectIcon = "object-icon"
    static let border = "border"
    static let borderFocus = "border-focus"
    static let shadow = "shadow"
    static let borderWidth = "border-width"
    static let focusRingWidth = "focus-ring-width"
    static let gapSmall = "gap-small"
    static let gapBase = "gap-base"
    static let paddingX = "padding-x"
    static let radiusSmall = "radius-small"
    static let radiusBase = "radius-base"
    static let radiusRound = "radius-round"
    static let fontSizeSmall = "font-size-small"
    static let fontSizeBase = "font-size-base"
    static let fontSizeLarge = "font-size-large"
    static let controlHeightSmall = "control-height-small"
    static let fieldHeight = "field-height"
    static let rowHeight = "row-height"
    static let iconSize = "icon-size"
    static let chevronSize = "chevron-size"
    static let expanderSize = "expander-size"
    static let toolbarHeight = "toolbar-height"
    static let toolbarPaddingX = "toolbar-padding-x"
    static let toolbarGap = "toolbar-gap"
    static let toolbarFontSize = "toolbar-font-size"
    static let toolbarSeparatorHeight = "toolbar-separator-height"
    static let toolbarButtonHeight = "toolbar-button-height"
    static let toolbarButtonPaddingX = "toolbar-button-padding-x"
    static let drawingBarWidth = "drawing-bar-width"
    static let drawingBarGap = "drawing-bar-gap"
    static let drawingBarPaddingY = "drawing-bar-padding-y"
    static let drawingBarDividerWidth = "drawing-bar-divider-width"
    static let drawingBarButtonWidth = "drawing-bar-button-width"
    static let drawingBarButtonHeight = "drawing-bar-button-height"
    static let shadowOffsetY = "shadow-offset-y"
    static let shadowBlur = "shadow-blur"
    static let menuMinWidth = "menu-min-width"
    static let dialogBodyPaddingY = "dialog-body-padding-y"
}

private enum ArgbLayout {
    static let channelMask: UInt32 = 0xFF
    static let alphaShift: UInt32 = 24
    static let redShift: UInt32 = 16
    static let greenShift: UInt32 = 8
    static let blueShift: UInt32 = 0
}

extension NenTheme {
    func color(_ name: String) -> Color {
        let palette = mode == .light ? NenTokens.lightColours : NenTokens.darkColours
        guard let argb = palette[name] else { return .clear }
        let channel = { (shift: UInt32) in Double((argb >> shift) & ArgbLayout.channelMask) / Double(ArgbLayout.channelMask) }
        return Color(
            .sRGB,
            red: channel(ArgbLayout.redShift),
            green: channel(ArgbLayout.greenShift),
            blue: channel(ArgbLayout.blueShift),
            opacity: channel(ArgbLayout.alphaShift)
        )
    }

    func size(_ name: String) -> CGFloat {
        let sizes = density == .compact ? NenTokens.compactSizes : NenTokens.touchSizes
        return sizes[name].map { CGFloat($0) } ?? 0
    }
}
