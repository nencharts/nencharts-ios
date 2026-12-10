import SwiftUI

/// Resolves the parts of one component kind's spec in a theme.
public struct NenSpec {
    /// The component kind, for example `button`.
    public let kind: String
    /// The theme the parts resolve in.
    public let theme: NenTheme

    /// Creates a spec reader for `kind` in `theme`.
    public init(kind: String, theme: NenTheme) {
        self.kind = kind
        self.theme = theme
    }

    /// The style of `part` in the state the flags select; `pressed` adds the pressed overlay.
    public func style(
        _ part: String,
        selected: Bool = false,
        pressed: Bool = false,
        focused: Bool = false,
        enabled: Bool = true
    ) -> NenResolvedStyle {
        let state: NenState = !enabled ? .disabled : focused ? .focus : selected ? .selected : .default
        var style = NenStyle.resolve(kind: kind, part: part, state: state, theme: theme)
        if pressed && enabled {
            style.overlayPercent = NenStyle.resolve(kind: kind, part: part, state: .pressed, theme: theme).overlayPercent
        }
        return style
    }

    /// The size token `token` in points for the theme's density, or 0 when it is unknown.
    public func size(_ token: String) -> CGFloat {
        let sizes = theme.density == .compact ? NenTokens.compactSizes : NenTokens.touchSizes
        return sizes[token].map { CGFloat($0) } ?? 0
    }
}

private enum NenSurfaceMetric {
    static let blurToRadius: CGFloat = 2
    static let identifierPrefix = "nen."
}

extension View {
    /// Sets the accessibility identifier `nen.<name>`.
    public func nenIdentifier(_ name: String) -> some View {
        accessibilityIdentifier(NenSurfaceMetric.identifierPrefix + name)
    }

    /// Draws the view on the surface `style` describes: padding, size, colours, borders and shadow.
    public func nenSurface(_ style: NenResolvedStyle) -> some View {
        modifier(NenSurface(style: style))
    }
}

struct NenSurface: ViewModifier {
    let style: NenResolvedStyle

    @ViewBuilder
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: style.radius)
        let drawn = content
            .padding(style.padding)
            .frame(width: style.width, height: style.height)
            .frame(minWidth: style.minWidth)
            .foregroundColor(style.foreground)
            .font(style.fontSize.map { Font.system(size: $0, weight: style.fontWeight ?? .regular) })
            .background(shape.fill(style.background ?? Color.clear))
            .overlay(
                shape
                    .fill((style.foreground ?? Color.primary).opacity(style.overlayOpacity))
                    .allowsHitTesting(false)
            )
            .overlay(shape.strokeBorder(style.border?.color ?? Color.clear, lineWidth: style.border?.width ?? 0))
            .overlay(shape.strokeBorder(style.outline?.color ?? Color.clear, lineWidth: style.outline?.width ?? 0))
            .overlay(alignment: .top) {
                Rectangle().fill(style.borderTop?.color ?? Color.clear).frame(height: style.borderTop?.width ?? 0)
            }
            .overlay(alignment: .bottom) {
                Rectangle().fill(style.borderBottom?.color ?? Color.clear).frame(height: style.borderBottom?.width ?? 0)
            }
        if let shadow = style.shadow {
            drawn
                .shadow(color: shadow.color, radius: shadow.near.blur / NenSurfaceMetric.blurToRadius, x: 0, y: shadow.near.offsetY)
                .shadow(color: shadow.color, radius: shadow.far.blur / NenSurfaceMetric.blurToRadius, x: 0, y: shadow.far.offsetY)
        } else {
            drawn
        }
    }
}

/// A button style that draws the spec part `part`, with the pressed overlay while held.
public struct NenPressStyle: ButtonStyle {
    let spec: NenSpec
    let part: String
    var selected = false
    var cell: NenButtonCell?
    var look: NenButtonLook?

    @Environment(\.isEnabled) private var isEnabled

    /// Creates the style for `part` of `spec`, optionally selected, sized by `cell` and restyled by `look`.
    public init(spec: NenSpec, part: String, selected: Bool = false, cell: NenButtonCell? = nil, look: NenButtonLook? = nil) {
        self.spec = spec
        self.part = part
        self.selected = selected
        self.cell = cell
        self.look = look
    }

    public func makeBody(configuration: Configuration) -> some View {
        var style = spec.style(part, selected: selected, pressed: configuration.isPressed, enabled: isEnabled)
        if let look { style = look.restyle(style, selected, isEnabled) }
        if let cell {
            style.width = cell.width
            style.height = cell.height
        }
        return configuration.label.nenSurface(style)
    }
}
