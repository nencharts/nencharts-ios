import SwiftUI

struct NenColorControl: View {
    let placeholder: String?
    let value: String?
    let act: (Any) -> Void

    @Environment(\.nenTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    private enum Constant {
        static let colour = "Colour"
        static let opacity = "Opacity"
        static let opacityMin = 0.0
        static let opacityMax = 100.0
        static let opacityStep = 1.0
        static let pickerHitOpacity = 0.02
    }

    private var spec: NenSpec { NenSpec(kind: "color", theme: theme) }
    private var sliderSpec: NenSpec { NenSpec(kind: "slider", theme: theme) }

    private var current: NenRgba {
        NenRgba.parse(value) ?? NenRgba.parse(placeholder) ?? NenRgba.fallback
    }

    var body: some View {
        let rgba = current
        let swatch = spec.style("swatch", enabled: isEnabled)
        HStack(spacing: spec.size("gap-base")) {
            Color.clear
                .nenSurface(swatch)
                .overlay(rgba.color.clipShape(RoundedRectangle(cornerRadius: swatch.radius)).padding(swatch.padding))
                .overlay(
                    ColorPicker(Constant.colour, selection: pickedColor(rgba), supportsOpacity: false)
                        .labelsHidden()
                        .opacity(Constant.pickerHitOpacity)
                )
                .accessibilityLabel(Constant.colour)
                .nenIdentifier("color.swatch")
            NenSliderBar(
                spec: sliderSpec,
                min: Constant.opacityMin,
                max: Constant.opacityMax,
                step: Constant.opacityStep,
                value: Double(rgba.opacityPercent),
                width: sliderSpec.size("slider-width")
            ) { percent in
                var next = rgba
                next.alpha = percent / Constant.opacityMax
                act(next.cssText)
            }
            .accessibilityLabel(Constant.opacity)
            .nenIdentifier("color.opacity")
            Text("\(rgba.opacityPercent)%")
                .frame(maxWidth: .infinity, alignment: .trailing)
                .nenSurface(spec.style("value", enabled: isEnabled))
        }
        .nenIdentifier("color")
    }

    private func pickedColor(_ rgba: NenRgba) -> Binding<Color> {
        Binding(
            get: { rgba.color },
            set: { picked in
                var next = NenRgba.from(picked)
                next.alpha = rgba.alpha
                act(next.cssText)
            }
        )
    }
}
