import SwiftUI

/// Draws the control `control` and sends the value the user picks to `act`.
///
/// `numberOptions` changes how a number control draws; the other controls ignore it.
///
/// `act` receives a value that `JSONSerialization` accepts: `Bool` for a switch, `Double` for a number or slider, `String` for text, colour, line style and select options, `NSNull` for an empty nullable number, `[[Int]]` for time ranges, and a `[String: Any]` for a level, interval range or table.
public struct NenControlView: View {
    public let control: Any
    public let act: (Any) -> Void
    public let numberOptions: NenNumberOptions

    public init(control: Any, numberOptions: NenNumberOptions = NenNumberOptions(), act: @escaping (Any) -> Void) {
        self.control = control
        self.numberOptions = numberOptions
        self.act = act
    }

    public init(control: NenControl, numberOptions: NenNumberOptions = NenNumberOptions(), act: @escaping (Any) -> Void) {
        self.control = control
        self.numberOptions = numberOptions
        self.act = act
    }

    public var body: some View {
        if let model = control as? NenControl {
            NenControlContent(model: model, numberOptions: numberOptions, act: act)
        }
    }
}

struct NenControlContent: View {
    let model: NenControl
    var numberOptions = NenNumberOptions()
    let act: (Any) -> Void

    @ViewBuilder
    var body: some View {
        switch model {
        case .`switch`(let icons, let label, let large, let value):
            overridable(\.switchControl) {
                NenSwitchControl(value: value, isLarge: large ?? false, icons: icons, label: label, act: act)
            }
        case .color(let placeholder, let value):
            overridable(\.color) { NenColorControl(placeholder: placeholder, value: value, act: act) }
        case .select(let label, let options, let value):
            overridable(\.select) { NenSelectControl(options: options, value: value, label: label, act: act) }
        case .number(let max, let min, let nullable, let placeholder, let step, let value):
            overridable(\.number) {
                NenNumberControl(max: max, min: min, nullable: nullable, placeholder: placeholder, step: step, value: value, options: numberOptions, act: act)
            }
        case .slider(let max, let min, let step, let value):
            overridable(\.slider) { NenSliderControl(min: min, max: max, step: step, value: value, act: act) }
        case .lineStyle(let value):
            overridable(\.lineStyle) { NenLineStyleControl(value: value, act: act) }
        case .text(let value):
            overridable(\.text) { NenTextControl(value: value, act: act) }
        case .timeRanges(let value):
            overridable(\.timeRanges) { NenTimeRangesControl(value: value, act: act) }
        case .level(let color, let value, let visible):
            overridable(\.level) { NenLevelControl(color: color, value: value, visible: visible, act: act) }
        case .intervalRange(let from, let max, let min, let to, let visible):
            overridable(\.intervalRange) {
                NenIntervalRangeControl(from: from, max: max, min: min, to: to, visible: visible, act: act)
            }
        case .table(let cells, let cols, let rows):
            overridable(\.table) { NenTableControl(cells: cells, cols: cols, rows: rows, act: act) }
        }
    }

    private func overridable<Content: View>(
        _ builder: KeyPath<NenComponents, NenComponentBuilder?>,
        @ViewBuilder content: () -> Content
    ) -> some View {
        NenOverridable(builder, model: model, act: act, content: content)
    }
}
