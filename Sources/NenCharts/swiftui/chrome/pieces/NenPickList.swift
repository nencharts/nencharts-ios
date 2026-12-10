import SwiftUI

enum NenPickText {
    static let search = "Search"
    static let searchIcon = "search"
    static let checkIcon = "check"
    static let pickList = "pickList"
}

@MainActor
struct NenPickRow<Lines: View, Trailing: View>: View {
    let icon: String?
    let isSelected: Bool
    var isHighlighted = false
    let press: () -> Void
    @ViewBuilder let lines: Lines
    @ViewBuilder let trailing: Trailing
    @Environment(\.nenTheme) private var theme

    private var spec: NenSpec { NenSpec(kind: NenPickText.pickList, theme: theme) }

    private var rowStyle: NenResolvedStyle {
        var style = spec.style("row", selected: isSelected)
        if isHighlighted {
            style.background = spec.style("row-highlighted").background
        }
        return style
    }

    var body: some View {
        let style = rowStyle
        let iconStyle = spec.style("icon")
        let checkStyle = spec.style("check")
        HStack(spacing: style.gap) {
            Button(action: press) {
                HStack(spacing: style.gap) {
                    if let icon {
                        NenIcon(icon, size: iconStyle.width ?? 0)
                            .foregroundColor(iconStyle.foreground)
                    }
                    VStack(alignment: .leading, spacing: spec.style("body").gap) {
                        lines
                    }
                    Spacer(minLength: 0)
                    if isSelected {
                        NenIcon(NenPickText.checkIcon, size: checkStyle.width ?? 0)
                            .foregroundColor(checkStyle.foreground)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            trailing
        }
        .nenSurface(style)
    }
}

struct NenPickName: View {
    let text: String
    @Environment(\.nenTheme) private var theme

    var body: some View {
        Text(text).nenSurface(NenSpec(kind: NenPickText.pickList, theme: theme).style("name"))
    }
}

struct NenPickLabel: View {
    let text: String
    @Environment(\.nenTheme) private var theme

    var body: some View {
        Text(text).nenSurface(NenSpec(kind: NenPickText.pickList, theme: theme).style("label"))
    }
}

struct NenPickDescription: View {
    let text: String
    @Environment(\.nenTheme) private var theme

    var body: some View {
        Text(text).nenSurface(NenSpec(kind: NenPickText.pickList, theme: theme).style("description"))
    }
}

struct NenPickSection: View {
    let text: String
    @Environment(\.nenTheme) private var theme

    var body: some View {
        Text(text)
            .frame(maxWidth: .infinity, alignment: .leading)
            .nenSurface(NenSpec(kind: NenPickText.pickList, theme: theme).style("section"))
            .accessibilityAddTraits(.isHeader)
    }
}

@MainActor
struct NenPickSearch: View {
    let search: String
    let change: (String) -> Void
    var submit: (() -> Void)?
    @State private var text = ""
    @Environment(\.nenTheme) private var theme

    var body: some View {
        HStack(spacing: theme.size(NenTokenName.gapSmall)) {
            NenIcon(NenPickText.searchIcon, size: theme.size(NenTokenName.iconSize))
                .foregroundColor(theme.color(NenTokenName.objectIcon))
            TextField(NenPickText.search, text: $text)
                .accessibilityLabel(NenPickText.search)
                .submitLabel(.go)
                .onSubmit { submit?() }
        }
        .nenField(theme)
        .onAppear { text = search }
        .onChange(of: text) { next in
            if next != search {
                change(next)
            }
        }
        .onChange(of: search) { next in
            if next != text {
                text = next
            }
        }
    }
}

@MainActor
struct NenPickTabs: View {
    let tabs: [NenDialogTab]
    let selected: String?
    let select: (String) -> Void
    @Environment(\.nenTheme) private var theme

    var body: some View {
        let spec = NenSpec(kind: "dialog", theme: theme)
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: spec.style("tabs").gap) {
                ForEach(tabs, id: \.id) { tab in
                    Button(tab.label) { select(tab.id) }
                        .buttonStyle(NenPressStyle(spec: spec, part: "tab", selected: tab.id == selected))
                        .accessibilityAddTraits(tab.id == selected ? .isSelected : [])
                }
            }
        }
    }
}
