import SwiftUI

struct NenSwitchControl: View {
    let value: Bool
    var isLarge = false
    var icons: NenSwitchIcons?
    var label: String?
    let act: (Any) -> Void

    @Environment(\.nenTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    private enum Label {
        static let on = "On"
        static let off = "Off"
    }

    private enum Part {
        static let track = "track"
        static let thumb = "thumb"
        static let largeSuffix = "-large"
        static let icon = "thumb-icon"
    }

    private var spec: NenSpec { NenSpec(kind: "switch", theme: theme) }

    @ViewBuilder
    private var thumbIcon: some View {
        if let icons {
            let style = spec.style(Part.icon, enabled: isEnabled)
            NenIcon(value ? icons.on : icons.off, size: style.width ?? 0)
                .foregroundStyle(style.foreground ?? Color.clear)
        }
    }

    var body: some View {
        let suffix = isLarge ? Part.largeSuffix : ""
        let thumb = spec.style(Part.thumb + suffix, enabled: isEnabled)
        Button {
            act(!value)
        } label: {
            HStack(spacing: 0) {
                if value { Spacer(minLength: 0) }
                Circle()
                    .fill(thumb.background ?? Color.clear)
                    .frame(width: thumb.width, height: thumb.height)
                    .overlay { thumbIcon }
                if !value { Spacer(minLength: 0) }
            }
        }
        .buttonStyle(NenPressStyle(spec: spec, part: Part.track + suffix, selected: value))
        .accessibilityValue(value ? Label.on : Label.off)
        .modifier(NenSwitchLabel(label: label))
    }
}

private struct NenSwitchLabel: ViewModifier {
    let label: String?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let label {
            content.accessibilityLabel(label)
        } else {
            content
        }
    }
}
