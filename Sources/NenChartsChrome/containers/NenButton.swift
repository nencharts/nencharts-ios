import SwiftUI

/// A fixed size for an icon button, and optionally a fixed width for its icon, in place of the button spec's sizes.
public struct NenButtonCell {
    let width: CGFloat?
    let height: CGFloat?
    let iconWidth: CGFloat?

    /// Creates a cell of `width` by `height` points, with the icon `iconWidth` points wide; nil keeps the spec's size.
    public init(width: CGFloat?, height: CGFloat?, iconWidth: CGFloat?) {
        self.width = width
        self.height = height
        self.iconWidth = iconWidth
    }
}

/// A restyling of a button's resolved style, and whether the button shows a chevron after its label.
public struct NenButtonLook {
    let restyle: (_ style: NenResolvedStyle, _ selected: Bool, _ enabled: Bool) -> NenResolvedStyle
    var hasChevron = false

    /// Creates a look that passes each resolved style through `restyle`.
    public init(restyle: @escaping (_ style: NenResolvedStyle, _ selected: Bool, _ enabled: Bool) -> NenResolvedStyle, hasChevron: Bool = false) {
        self.restyle = restyle
        self.hasChevron = hasChevron
    }
}

private enum NenButtonToken {
    static let chevronIcon = "chevronDown"
    static let chevronSize = "chevron-size"
}

/// Draws a button for `model` and sends the button id to `act` when it is pressed.
public struct NenButton: View {
    public let model: Any
    public let act: (Any) -> Void
    var cell: NenButtonCell?
    var look: NenButtonLook?

    public init(model: Any, act: @escaping (Any) -> Void) {
        self.model = model
        self.act = act
    }

    public init(model: NenButtonModel, act: @escaping (Any) -> Void) {
        self.model = model
        self.act = act
    }

    /// Draws `model` in a fixed `cell` and restyled by `look`.
    public init(model: NenButtonModel, cell: NenButtonCell?, look: NenButtonLook? = nil, act: @escaping (Any) -> Void) {
        self.model = model
        self.act = act
        self.cell = cell
        self.look = look
    }

    public var body: some View {
        if let button = model as? NenButtonModel {
            NenOverridable(\.button, model: button, act: act) {
                NenButtonContent(model: button, cell: cell, look: look) { act($0) }
            }
        }
    }
}

struct NenButtonContent: View {
    let model: NenButtonModel
    var cell: NenButtonCell?
    var look: NenButtonLook?
    let press: (String) -> Void

    @Environment(\.nenTheme) private var theme

    private var spec: NenSpec { NenSpec(kind: "button", theme: theme) }
    private var isBusy: Bool { model.busy == true }

    var body: some View {
        let iconSize = spec.size("icon-size")
        let isIcon = model.variant == .icon
        Button {
            if !model.state.disabled && !isBusy { press(model.id) }
        } label: {
            HStack(spacing: spec.style(model.variant.rawValue).gap) {
                if let icon = model.icon {
                    if let iconWidth = cell?.iconWidth {
                        NenIcon(icon, width: iconWidth)
                    } else {
                        NenIcon(icon, size: iconSize)
                    }
                }
                if !isIcon {
                    Text(model.label)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
                if look?.hasChevron == true {
                    NenIcon(NenButtonToken.chevronIcon, size: spec.size(NenButtonToken.chevronSize))
                }
                if isBusy {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(spec.style("spinner").foreground)
                        .frame(width: iconSize, height: iconSize)
                }
            }
        }
        .buttonStyle(NenPressStyle(spec: spec, part: model.variant.rawValue, selected: model.state.active, cell: cell, look: look))
        .disabled(model.state.disabled)
        .accessibilityLabel(model.label)
        .accessibilityAddTraits(model.state.active ? .isSelected : [])
        .nenIdentifier("button." + model.id)
    }
}
