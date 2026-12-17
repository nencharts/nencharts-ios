import SwiftUI

private enum StrategyDialogText {
    static let switchId = "strategySwitch"
    static let deleteId = "strategyDelete"
}

/// The keep-or-cancel question asked before another strategy replaces one whose backtest runs, and the question that asks whether to delete the shown strategy.
@MainActor
struct NenStrategyDialogs: View {
    let chart: NenChartModel

    var body: some View {
        NenStoreView(chart: chart, kind: NenStrategyTesterAction.kind) { (model: NenStrategyTesterModel, store) in
            NenStrategyDialogsContent(model: model, send: { store.send($0) })
        }
    }
}

@MainActor
struct NenStrategyDialogsContent: View {
    let model: NenStrategyTesterModel
    let send: (NenStrategyTesterAction) -> Void
    @Environment(\.nenTheme) private var theme

    var body: some View {
        ZStack {
            if let dialog = model.switchDialog {
                NenDialog(
                    model: dialogModel(id: StrategyDialogText.switchId, title: dialog.title, buttons: dialog.buttons),
                    act: { press($0, dismissId: nil) }
                ) {
                    VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
                        paragraph(dialog.body)
                        if let percent = dialog.percent {
                            NenProgressBar(percent: percent)
                        }
                    }
                }
            }
            if let dialog = model.deleteDialog {
                NenDialog(
                    model: dialogModel(id: StrategyDialogText.deleteId, title: dialog.title, buttons: dialog.buttons),
                    act: { press($0, dismissId: dialog.buttons.first?.id) }
                ) {
                    paragraph(dialog.body)
                }
            }
        }
    }

    private func dialogModel(id: String, title: String, buttons: [NenButtonModel]) -> NenDialogModel {
        NenDialogModel(
            actions: buttons.map {
                NenDialogAction(danger: $0.variant == .danger, id: $0.id, label: $0.label, primary: $0.variant == .primary)
            },
            id: id,
            open: true,
            size: .small,
            title: title
        )
    }

    private func paragraph(_ text: String) -> some View {
        Text(text)
            .font(.system(size: theme.size(NenTokenName.fontSizeBase)))
            .foregroundColor(theme.color(NenTokenName.objectPrimary))
    }

    private func press(_ value: Any, dismissId: String?) {
        if let id = value as? String {
            send(NenStrategyTesterAction.press(id: id))
        } else if let dismissId {
            send(NenStrategyTesterAction.press(id: dismissId))
        } else {
            send(NenStrategyTesterAction.dismissSwitch)
        }
    }
}

struct NenProgressBar: View {
    let percent: Int
    @Environment(\.nenTheme) private var theme

    private enum Constant {
        static let fullPercent = 100.0
    }

    private var spec: NenSpec { NenSpec(kind: "progress", theme: theme) }

    var body: some View {
        let track = spec.style("track")
        let fill = spec.style("fill")
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: track.radius).fill(track.background ?? Color.clear)
                RoundedRectangle(cornerRadius: fill.radius)
                    .fill(fill.background ?? Color.clear)
                    .frame(width: proxy.size.width * Double(percent) / Constant.fullPercent)
            }
        }
        .frame(height: track.height)
        .accessibilityValue("\(percent)%")
        .nenIdentifier("progress")
    }
}
