import SwiftUI

struct NenSelectControl: View {
    let options: [NenSelectOption]
    let value: NenControlValue?
    var label: String?
    let act: (Any) -> Void

    @Environment(\.nenTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    private enum Constant {
        static let noSelection = -1
        static let chevronIcon = "chevronDown"
    }

    private var spec: NenSpec { NenSpec(kind: "select", theme: theme) }

    private var pickedIndex: Int {
        options.firstIndex { $0.value == value } ?? Constant.noSelection
    }

    var body: some View {
        let chevron = spec.style("chevron", enabled: isEnabled)
        let field = spec.style("field", enabled: isEnabled)
        Menu {
            Picker("", selection: pickBinding) {
                ForEach(options.indices, id: \.self) { index in
                    Text(options[index].label).tag(index)
                }
            }
        } label: {
            HStack(spacing: field.gap) {
                Text(options.indices.contains(pickedIndex) ? options[pickedIndex].label : "")
                    .foregroundColor(spec.style("value", enabled: isEnabled).foreground)
                Spacer(minLength: 0)
                NenIcon(Constant.chevronIcon, size: chevron.height ?? 0)
                    .foregroundColor(chevron.foreground)
            }
            .nenSurface(field)
        }
        .modifier(NenSelectLabel(label: label))
        .accessibilityValue(options.indices.contains(pickedIndex) ? options[pickedIndex].label : "")
    }

    private var pickBinding: Binding<Int> {
        Binding(
            get: { pickedIndex },
            set: { index in
                guard options.indices.contains(index) else { return }
                act(options[index].value.actValue)
            }
        )
    }
}

extension Optional where Wrapped == NenControlValue {
    /// The value a select sends to `act`: the text, number or flag, or `NSNull` for no value.
    public var actValue: Any {
        switch self {
        case .text(let text): return text
        case .number(let number): return number
        case .flag(let flag): return flag
        case nil: return NSNull()
        }
    }
}

private struct NenSelectLabel: ViewModifier {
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
