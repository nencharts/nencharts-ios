import SwiftUI

/// The colour mode of the chrome.
public enum NenMode {
    case light
    case dark
}

/// The size scale of the chrome. `touch` has larger targets and suits fingers; `compact` suits a pointer.
public enum NenDensity {
    case compact
    case touch
}

/// The interaction state a part is drawn in. Every state starts from `default` and overrides what its spec names.
public enum NenState: String {
    case `default`
    case selected
    case hover
    case pressed
    case focus
    case disabled
}

/// The mode and density the chrome resolves its styles with.
public struct NenTheme: Equatable {
    public var mode: NenMode
    public var density: NenDensity

    /// Creates a theme. The default is dark with the `compact` density, the look of the React Native and web chrome.
    public init(mode: NenMode = .dark, density: NenDensity = .compact) {
        self.mode = mode
        self.density = density
    }
}

/// A line of one colour and width.
public struct NenBorder: Equatable {
    public let color: Color
    public let width: CGFloat
}

/// One drop shadow layer.
public struct NenShadowLayer: Equatable {
    public let offsetY: CGFloat
    public let blur: CGFloat
    public let spread: CGFloat
}

/// A panel shadow: a tight near layer under a wide far layer, both in `color`.
public struct NenShadow: Equatable {
    public let color: Color
    public let near: NenShadowLayer
    public let far: NenShadowLayer
}

/// Everything a renderer draws one part with. A value the spec does not set is `nil` or zero.
public struct NenResolvedStyle: Equatable {
    public var background: Color?
    public var foreground: Color?
    public var border: NenBorder?
    public var borderTop: NenBorder?
    public var borderBottom: NenBorder?
    public var outline: NenBorder?
    public var stroke: Color?
    public var width: CGFloat?
    public var minWidth: CGFloat?
    public var height: CGFloat?
    public var padding = EdgeInsets()
    public var radius: CGFloat = 0
    public var fontSize: CGFloat?
    public var fontWeight: Font.Weight?
    public var gap: CGFloat = 0
    public var overlayPercent: Double = 0
    public var shadow: NenShadow?

    /// The overlay strength as an opacity from 0 to 1.
    public var overlayOpacity: Double { overlayPercent / NenStyle.percentScale }
}

private extension Color {
    init(argb: UInt32) {
        let channel = { (shift: UInt32) in Double((argb >> shift) & NenStyle.channelMask) / Double(NenStyle.channelMask) }
        self.init(
            .sRGB,
            red: channel(NenStyle.redShift),
            green: channel(NenStyle.greenShift),
            blue: channel(NenStyle.blueShift),
            opacity: channel(NenStyle.alphaShift)
        )
    }
}

private enum Property {
    static let background = "background-color"
    static let foreground = "color"
    static let borderColor = "border-color"
    static let borderWidth = "border-width"
    static let borderTopColor = "border-top-color"
    static let borderTopWidth = "border-top-width"
    static let borderBottomColor = "border-bottom-color"
    static let borderBottomWidth = "border-bottom-width"
    static let outlineColor = "outline-color"
    static let outlineWidth = "outline-width"
    static let stroke = "stroke"
    static let width = "width"
    static let minWidth = "min-width"
    static let height = "height"
    static let padding = "padding"
    static let paddingInline = "padding-inline"
    static let paddingBlock = "padding-block"
    static let paddingTop = "padding-top"
    static let paddingBottom = "padding-bottom"
    static let radius = "border-radius"
    static let fontSize = "font-size"
    static let gap = "gap"
    static let overlay = "overlay"
    static let shadow = "shadow"
}

private enum ShadowToken {
    static let nearOffsetY = "shadow-near-offset-y"
    static let nearBlur = "shadow-near-blur"
    static let farOffsetY = "shadow-far-offset-y"
    static let farBlur = "shadow-far-blur"
    static let farSpread = "shadow-far-spread"
}

/// Resolves spec cells into drawable styles.
public enum NenStyle {
    fileprivate static let percentScale = 100.0
    fileprivate static let channelMask: UInt32 = 0xFF
    fileprivate static let alphaShift: UInt32 = 24
    fileprivate static let redShift: UInt32 = 16
    fileprivate static let greenShift: UInt32 = 8
    fileprivate static let blueShift: UInt32 = 0
    private static let rowSeparator: Character = "|"
    private static let rowFieldCount = 4

    private static let cells: [String: [String: String]] = {
        var table: [String: [String: String]] = [:]
        for (kind, rows) in NenSpecs.rows {
            for row in rows {
                let fields = row.split(separator: rowSeparator).map(String.init)
                guard fields.count == rowFieldCount else { continue }
                table[cellKey(kind: kind, part: fields[1], state: fields[0]), default: [:]][fields[2]] = fields[3]
            }
        }
        return table
    }()

    private static func cellKey(kind: String, part: String, state: String) -> String {
        [kind, part, state].joined(separator: String(rowSeparator))
    }

    /// Resolves the style of `part` of the spec `kind` in `state` under `theme`.
    public static func resolve(kind: String, part: String, state: NenState = .default, theme: NenTheme = NenTheme()) -> NenResolvedStyle {
        var tokens = cells[cellKey(kind: kind, part: part, state: NenState.default.rawValue)] ?? [:]
        if state != .default {
            tokens.merge(cells[cellKey(kind: kind, part: part, state: state.rawValue)] ?? [:]) { _, override in override }
        }
        let palette = theme.mode == .light ? NenTokens.lightColours : NenTokens.darkColours
        let sizes = theme.density == .compact ? NenTokens.compactSizes : NenTokens.touchSizes
        let colour = { (property: String) -> Color? in
            tokens[property].flatMap { palette[$0] }.map { Color(argb: $0) }
        }
        let sizeNamed = { (token: String) -> CGFloat? in sizes[token].map { CGFloat($0) } }
        let size = { (property: String) -> CGFloat? in tokens[property].flatMap(sizeNamed) }
        let foreground = colour(Property.foreground)
        let border = { (colorProperty: String, widthProperty: String) -> NenBorder? in
            size(widthProperty).map { NenBorder(color: colour(colorProperty) ?? foreground ?? Color.clear, width: $0) }
        }

        var style = NenResolvedStyle()
        style.background = colour(Property.background)
        style.foreground = foreground
        style.border = border(Property.borderColor, Property.borderWidth)
        style.borderTop = border(Property.borderTopColor, Property.borderTopWidth)
        style.borderBottom = border(Property.borderBottomColor, Property.borderBottomWidth)
        style.outline = border(Property.outlineColor, Property.outlineWidth)
        style.stroke = colour(Property.stroke)
        style.width = size(Property.width)
        style.minWidth = size(Property.minWidth)
        style.height = size(Property.height)
        style.radius = size(Property.radius) ?? 0
        style.fontSize = size(Property.fontSize)
        style.gap = size(Property.gap) ?? 0
        style.overlayPercent = tokens[Property.overlay].flatMap { NenTokens.overlays[$0] } ?? 0
        style.padding = padding(size)
        style.shadow = tokens[Property.shadow].flatMap { palette[$0] }.map { shadow(color: Color(argb: $0), sizeNamed: sizeNamed) }
        return style
    }

    private static func padding(_ size: (String) -> CGFloat?) -> EdgeInsets {
        let all = size(Property.padding)
        let inline = size(Property.paddingInline) ?? all ?? 0
        let block = size(Property.paddingBlock) ?? all ?? 0
        return EdgeInsets(
            top: size(Property.paddingTop) ?? block,
            leading: inline,
            bottom: size(Property.paddingBottom) ?? block,
            trailing: inline
        )
    }

    private static func shadow(color: Color, sizeNamed size: (String) -> CGFloat?) -> NenShadow {
        NenShadow(
            color: color,
            near: NenShadowLayer(offsetY: size(ShadowToken.nearOffsetY) ?? 0, blur: size(ShadowToken.nearBlur) ?? 0, spread: 0),
            far: NenShadowLayer(offsetY: size(ShadowToken.farOffsetY) ?? 0, blur: size(ShadowToken.farBlur) ?? 0, spread: size(ShadowToken.farSpread) ?? 0)
        )
    }
}
