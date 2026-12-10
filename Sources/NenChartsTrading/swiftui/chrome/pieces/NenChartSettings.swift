import SwiftUI

private enum ChartSettingsText {
    static let endSlot = "chartSettings.end"
    static let saveLabel = "Save as template"
    static let deleteLabel = "Delete"
    static let namePlaceholder = "Template name"
    static let saveId = "save"
    static let defaultsId = "defaults"
    static let okId = "ok"
    static let cancelId = "cancel"
}

/// The chart settings dialog with its tabs, setting rows and saved templates.
@MainActor
public struct NenChartSettings: View {
    private let chart: NenChartModel

    public init(chart: NenChartModel) {
        self.chart = chart
    }

    public var body: some View {
        NenStoreView(chart: chart, kind: NenChartSettingsAction.kind) { (model: NenChartSettingsModel, store) in
            NenChartSettingsContent(model: model, store: store)
        }
    }
}

@MainActor
private struct NenChartSettingsContent: View {
    let model: NenChartSettingsModel
    let store: NenChromeStore<NenChartSettingsModel>
    @State private var templateName = ""
    @Environment(\.nenTheme) private var theme

    var body: some View {
        NenSettingsDialog(
            dialog: model.dialog,
            sections: model.sections,
            slotName: ChartSettingsText.endSlot,
            handlers: NenSettingsHandlers(
                press: press,
                selectTab: { store.send(NenChartSettingsAction.selectTab(tab: $0)) },
                dismiss: { store.send(NenChartSettingsAction.cancel) },
                change: { store.send(NenChartSettingsAction.change(row: $0, value: $1)) }
            )
        ) {
            templates
        }
    }

    private var templates: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapSmall)) {
            HStack(spacing: theme.size(NenTokenName.gapSmall)) {
                TextField(ChartSettingsText.namePlaceholder, text: $templateName)
                    .nenField(theme)
                    .onSubmit(saveTemplate)
                NenButton(
                    model: NenButtons.model(id: ChartSettingsText.saveId, label: ChartSettingsText.saveLabel, variant: .secondary),
                    act: { _ in saveTemplate() }
                )
            }
            if let message = model.saveError {
                Text(message)
                    .font(.system(size: theme.size(NenTokenName.fontSizeSmall)))
                    .foregroundColor(theme.color(NenTokenName.objectSecondary))
            }
            ForEach(model.templates, id: \.self) { name in
                HStack(spacing: theme.size(NenTokenName.gapSmall)) {
                    NenButton(model: NenButtons.model(id: name, label: name, variant: .secondary), act: { _ in
                        store.send(NenChartSettingsAction.applyTemplate(name: name))
                    })
                    NenButton(model: NenButtons.model(id: name, label: ChartSettingsText.deleteLabel, variant: .secondary), act: { _ in
                        store.send(NenChartSettingsAction.deleteTemplate(name: name))
                    })
                }
            }
        }
    }

    private func saveTemplate() {
        let name = templateName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        store.send(NenChartSettingsAction.saveTemplate(name: name))
        templateName = ""
    }

    private func press(_ id: String) {
        switch id {
        case ChartSettingsText.defaultsId: store.send(NenChartSettingsAction.defaults)
        case ChartSettingsText.okId: store.send(NenChartSettingsAction.ok)
        case ChartSettingsText.cancelId: store.send(NenChartSettingsAction.cancel)
        default: break
        }
    }
}
