import SwiftUI

struct NenPanelTab {
    let id: String
    let label: String
    let isSelected: Bool
    let isDisabled: Bool
}

struct NenPanelTabs: View {
    let tabs: [NenPanelTab]
    let isSub: Bool
    let choose: (String) -> Void
    @Environment(\.nenTheme) private var theme

    private var spec: NenSpec { NenSpec(kind: "panelTabs", theme: theme) }

    var body: some View {
        let strip = spec.style(isSub ? "sub-strip" : "strip")
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: strip.gap) {
                ForEach(tabs, id: \.id) { tab in
                    Button {
                        choose(tab.id)
                    } label: {
                        Text(tab.label).lineLimit(1)
                    }
                    .buttonStyle(NenPressStyle(spec: spec, part: isSub ? "sub-tab" : "tab", selected: tab.isSelected))
                    .disabled(tab.isDisabled)
                    .accessibilityAddTraits(tab.isSelected ? .isSelected : [])
                    .nenIdentifier("panelTab." + tab.id)
                }
            }
            .nenSurface(strip)
        }
    }
}
