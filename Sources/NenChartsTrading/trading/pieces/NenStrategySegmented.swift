import SwiftUI

/// A select drawn as a segmented control across the full width: one button per option, the picked one selected.
struct NenStrategySegmented: View {
    let options: [NenSelectOption]
    let value: NenControlValue?
    let label: String?
    let act: (Any) -> Void
    @Environment(\.nenTheme) private var theme

    private var spec: NenSpec { NenSpec(kind: "segmented", theme: theme) }

    var body: some View {
        let root = spec.style("root")
        HStack(spacing: root.gap) {
            ForEach(options.indices, id: \.self) { index in
                let isSelected = options[index].value == value
                Button {
                    act(options[index].value.actValue)
                } label: {
                    Text(options[index].label).lineLimit(1).frame(maxWidth: .infinity)
                }
                .buttonStyle(NenPressStyle(spec: spec, part: "option", selected: isSelected))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .nenSurface(root)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label ?? "")
        .nenIdentifier("strategySegmented")
    }
}
