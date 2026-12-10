import SwiftUI

/// Draws settings sections as titled lists of rows, each row a label and its control.
///
/// `change` receives the id of the row and the value its control sent.
public struct NenSettingsRows: View {
    public let sections: [NenSection]
    public let change: (String, Any) -> Void

    @Environment(\.nenTheme) private var theme

    public init(sections: [NenSection], change: @escaping (String, Any) -> Void) {
        self.sections = sections
        self.change = change
    }

    private var dialogSpec: NenSpec { NenSpec(kind: "dialog", theme: theme) }

    public var body: some View {
        let gap = dialogSpec.size("gap-base")
        VStack(alignment: .leading, spacing: dialogSpec.size("gap-large")) {
            ForEach(sections, id: \.id) { section in
                VStack(alignment: .leading, spacing: gap) {
                    title(section.title)
                    ForEach(section.rows.filter { $0.visible }, id: \.id) { row in
                        rowView(row)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func title(_ text: String) -> some View {
        let header = dialogSpec.style("header")
        let body = dialogSpec.style("container")
        return Text(text)
            .font(body.fontSize.map { Font.system(size: $0, weight: .semibold) })
            .foregroundColor(header.foreground)
            .padding(.top, dialogSpec.size("gap-large"))
            .nenIdentifier("settings.title")
    }

    private func rowView(_ row: NenRow) -> some View {
        let label = dialogSpec.style("container")
        return HStack(spacing: dialogSpec.size("gap-large")) {
            Text(row.label)
                .font(label.fontSize.map { Font.system(size: $0) })
                .foregroundColor(label.foreground)
                .frame(maxWidth: .infinity, alignment: .leading)
            NenControlView(control: row.control) { change(row.id, $0) }
                .fixedSize(horizontal: true, vertical: false)
                .disabled(row.disabled)
        }
        .frame(minHeight: dialogSpec.size("row-height"))
        .nenIdentifier("settings.row." + row.id)
    }
}
