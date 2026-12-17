import SwiftUI
import UIKit

/// The strategies the panel lists, grouped, with the search field and the New strategy button; the list view and the picker's dropdown both draw it.
@MainActor
struct NenStrategyList: View {
    let list: NenStrategyListModel
    let pickedName: String?
    let search: (String) -> Void
    let pick: (String) -> Void
    let newStrategy: () -> Void
    @State private var text = ""
    @Environment(\.nenTheme) private var theme

    private var spec: NenSpec { NenSpec(kind: "pickList", theme: theme) }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            HStack(spacing: theme.size(NenTokenName.gapBase)) {
                HStack(spacing: theme.size(NenTokenName.gapSmall)) {
                    NenIcon("search", size: theme.size(NenTokenName.iconSize))
                        .foregroundColor(theme.color(NenTokenName.objectSecondary))
                    TextField(list.searchPlaceholder, text: $text)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                        .nenIdentifier("strategyList.search")
                }
                .nenField(theme)
                NenButton(model: list.newButton, act: { _ in newStrategy() })
            }
            VStack(alignment: .leading, spacing: spec.style("list").gap) {
                ForEach(list.sections, id: \.id) { section in
                    Text(section.title)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .nenSurface(spec.style("section"))
                    ForEach(section.rows, id: \.name) { row in
                        rowView(row)
                    }
                }
            }
        }
        .onAppear { text = list.search }
        .onChange(of: text) { next in
            if next != list.search {
                search(next)
            }
        }
        .onChange(of: list.search) { next in
            if next != text {
                text = next
            }
        }
        .nenIdentifier("strategyList")
    }

    private func rowView(_ row: NenStrategyListRow) -> some View {
        let isPicked = row.isActive || row.name == pickedName
        return Button {
            pick(row.name)
        } label: {
            VStack(alignment: .leading, spacing: spec.style("body").gap) {
                HStack {
                    Text(row.label).nenText(spec.style("name"))
                    Spacer(minLength: 0)
                    if isPicked {
                        NenIcon("check", size: spec.size("icon-size"))
                            .foregroundColor(spec.style("check").foreground)
                    }
                }
                if let description = row.description {
                    Text(description).nenText(spec.style("description"))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(NenPressStyle(spec: spec, part: "row", selected: isPicked))
        .accessibilityAddTraits(isPicked ? .isSelected : [])
        .nenIdentifier("strategyList.row." + row.name)
    }
}

/// The card that suggests asking Claude for a strategy, with an example prompt and the Copy button.
struct NenStrategyAskCard: View {
    let card: NenStrategyAskCardModel
    @Environment(\.nenTheme) private var theme

    private var spec: NenSpec { NenSpec(kind: "card", theme: theme) }

    var body: some View {
        VStack(alignment: .leading, spacing: spec.style("root").gap) {
            Text(card.title).nenText(spec.style("body"))
            Text(card.prompt).nenText(spec.style("title"))
            NenButton(
                model: NenButtons.model(id: "copy", label: card.copyLabel, variant: .plain),
                act: { _ in UIPasteboard.general.string = card.prompt }
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .nenSurface(spec.style("root"))
        .nenIdentifier("strategyAskCard")
    }
}
