import SwiftUI

struct NenSliderBar: View {
    let spec: NenSpec
    let min: Double
    let max: Double
    let step: Double
    let value: Double
    var width: CGFloat?
    let onChange: (Double) -> Void

    @Environment(\.isEnabled) private var isEnabled
    @State private var isDragging = false

    private var ratio: Double {
        max == min ? 0 : (NenStepMath.clamp(value, min: min, max: max) - min) / (max - min)
    }

    var body: some View {
        let track = spec.style("track", enabled: isEnabled)
        let fill = spec.style("fill", enabled: isEnabled)
        let thumb = spec.style("thumb", pressed: isDragging, enabled: isEnabled)
        let thumbSize = thumb.width ?? 0
        GeometryReader { proxy in
            let trackWidth = proxy.size.width
            ZStack(alignment: .leading) {
                Color.clear.nenSurface(track)
                Color.clear.nenSurface(fill).frame(width: trackWidth * ratio)
                Color.clear.nenSurface(thumb).offset(x: trackWidth * ratio - thumbSize / 2)
            }
            .frame(height: thumb.height, alignment: .leading)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        guard isEnabled else { return }
                        isDragging = true
                        send(valueAt(drag.location.x, in: trackWidth))
                    }
                    .onEnded { _ in isDragging = false }
            )
        }
        .frame(width: width, height: thumb.height)
        .frame(minWidth: width ?? spec.size("slider-width"))
        .accessibilityElement()
        .accessibilityValue(NenNumberText.text(value))
        .accessibilityAdjustableAction { direction in
            let sign = direction == .increment ? 1.0 : -1.0
            send(NenStepMath.stepBy(value, sign * step))
        }
    }

    private func send(_ next: Double) {
        let picked = NenStepMath.clamp(next, min: min, max: max)
        if picked != value { onChange(picked) }
    }

    private func valueAt(_ x: CGFloat, in trackWidth: CGFloat) -> Double {
        let position = trackWidth == 0 ? 0 : Swift.min(1, Swift.max(0, Double(x / trackWidth)))
        return NenStepMath.snapToStep(min + position * (max - min), origin: min, step: step)
    }
}

struct NenSliderControl: View {
    let min: Double
    let max: Double
    let step: Double
    let value: Double
    let act: (Any) -> Void

    @Environment(\.nenTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    private var spec: NenSpec { NenSpec(kind: "slider", theme: theme) }

    var body: some View {
        HStack(spacing: spec.style("root").gap) {
            NenSliderBar(spec: spec, min: min, max: max, step: step, value: value, width: spec.size("slider-width")) { act($0) }
            Text(NenNumberText.text(value))
                .frame(maxWidth: .infinity, alignment: .trailing)
                .nenSurface(spec.style("value", enabled: isEnabled))
        }
        .nenIdentifier("slider")
    }
}
