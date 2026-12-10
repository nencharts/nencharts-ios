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
}

enum NenTradingMetric {
    static let mutedOpacity = 0.5
    static let unrankedOpacity = 0.4
    static let fullIntensity = 1.0
    static let fullOpacity = 1.0
}

extension NenTheme {
    func color(of tone: NenCellTone?) -> Color? {
        switch tone {
        case .up: return color(NenTradingTokenName.positive)
        case .down: return color(NenTradingTokenName.negative)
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
