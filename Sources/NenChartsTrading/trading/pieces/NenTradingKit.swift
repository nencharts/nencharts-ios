import SwiftUI

extension NenLayoutAction: NenStoreAction {}
extension NenStrategyTesterAction: NenStoreAction {}
extension NenResultsPanelAction: NenStoreAction {}
extension NenPineInputsAction: NenStoreAction {}

enum NenTradingTokenName {
    static let positive = "positive"
    static let negative = "negative"
    static let backgroundInteractive = "background-interactive"
    static let objectOnInteractive = "object-on-interactive"
    static let controlHeightSmall = "control-height-small"
    static let fontSizeTitle = "font-size-title"
    static let gapLarge = "gap-large"
    static let dialogWidth = "dialog-width"
    static let dialogMaxHeight = "dialog-max-height"
    static let fieldWidthText = "field-width-text"
    static let fieldWidthNumber = "field-width-number"
    static let warning = "warning"
    static let danger = "danger"
    static let backgroundSelected = "background-selected"
}

enum NenTradingMetric {
    static let mutedOpacity = 0.5
    static let unrankedOpacity = 0.4
    static let defaultValueOpacity = 0.6
    static let fullIntensity = 1.0
    static let fullOpacity = 1.0
    static let millisecondsPerSecond = 1000.0
    static let secondsPerMinute = 60
    static let sparklineHeight: CGFloat = 54
}

extension NenHostClock {
    static func current() -> NenHostClock {
        let now = Date()
        return NenHostClock(
            nowMs: now.timeIntervalSince1970 * NenTradingMetric.millisecondsPerSecond,
            utcOffsetMinutes: TimeZone.current.secondsFromGMT(for: now) / NenTradingMetric.secondsPerMinute
        )
    }
}

extension View {
    func nenText(_ style: NenResolvedStyle) -> some View {
        font(style.fontSize.map { Font.system(size: $0, weight: style.fontWeight ?? .regular) })
            .foregroundColor(style.foreground)
    }
}

extension NenTheme {
    func color(of tone: NenCellTone?) -> Color? {
        switch tone {
        case .up: return color(NenTradingTokenName.positive)
        case .down: return color(NenTradingTokenName.negative)
        case .muted: return color(NenTokenName.objectSecondary)
        case nil: return nil
        }
    }
}

extension NenControlValue {
    init?(any value: Any) {
        switch value {
        case let text as String:
            self = .text(text)
        case let number as NSNumber:
            self = CFGetTypeID(number) == CFBooleanGetTypeID() ? .flag(number.boolValue) : .number(number.doubleValue)
        default:
            return nil
        }
    }
}

struct NenAnchoredMenu: View {
    let menu: NenMenuModel
    let act: (Any) -> Void
    @State private var areaOrigin = CGPoint.zero

    private static let areaId = "menuArea"

    var body: some View {
        ZStack {
            Color.clear
                .allowsHitTesting(false)
                .background(
                    GeometryReader { proxy in
                        Color.clear.preference(key: NenFrameKey.self, value: [Self.areaId: proxy.frame(in: .global)])
                    }
                )
            NenMenu(model: menu.movedBy(CGPoint(x: -areaOrigin.x, y: -areaOrigin.y)), act: act)
        }
        .onPreferenceChange(NenFrameKey.self) { areaOrigin = $0[Self.areaId]?.origin ?? .zero }
    }
}
