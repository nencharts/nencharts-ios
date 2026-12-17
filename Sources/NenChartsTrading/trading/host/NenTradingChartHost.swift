import Combine
import Foundation

private enum ChartHostEventName {
    static let saveScripts = "saveScripts"
    static let itemPress = "itemPress"
    static let symbolChange = "symbolChange"
    static let datafeedChange = "datafeedChange"
    static let periodChange = "periodChange"
    static let cellEvents = [symbolChange, datafeedChange, periodChange]
}

private enum ChartHostCall {
    static let toolbarStore = "toolbar"
    static let layoutItemId = "layout"
}

private struct SaveScriptsPayload: Decodable {
    let kind: NenScriptKind
    let scripts: [NenScript]
}

private struct ItemPressPayload: Decodable {
    let store: String
    let id: String
    let anchor: NenAnchorRect?
}

/// Answers what the Trading stores of one chart ask of a host: loads the saved custom scripts into the Pine inputs store, saves them when the store asks, shows or hides the Strategies and Custom toolbar entries, and, when it serves a layout cell, shows the Layout button and reports its presses. `NenTradingChrome` and `NenTradingHost` run one per chart; create one yourself only when you draw the pieces without them.
@MainActor
public final class NenTradingChartHost {
    private let chart: NenChartModel
    private let scripts: NenScriptsPersistence
    private let hasToolbarEntries: Bool
    private let layoutPress: ((NenAnchorRect?) -> Void)?
    private let cellId: String?
    private let layoutAct: ((NenLayoutAction) -> Void)?
    private var eventSink: AnyCancellable?
    private var isLayoutButtonShown: Bool?

    /// - Parameters:
    ///   - chart: The chart whose Trading stores to serve.
    ///   - scripts: Where custom scripts are saved. The default keeps them in memory.
    ///   - hasToolbarEntries: Whether the toolbar lists the Strategies and Custom entries.
    ///   - layoutPress: Called with the button's anchor when the Layout toolbar button is pressed; nil for a chart that is not a layout cell.
    ///   - cellId: The layout cell the chart draws; nil for a chart that is not a layout cell.
    ///   - layoutAct: Receives `updateCell` when the cell's chart changes symbol, datafeed or period.
    public init(
        chart: NenChartModel,
        scripts: NenScriptsPersistence = NenMemoryScripts(),
        hasToolbarEntries: Bool = true,
        layoutPress: ((NenAnchorRect?) -> Void)? = nil,
        cellId: String? = nil,
        layoutAct: ((NenLayoutAction) -> Void)? = nil
    ) {
        self.cellId = cellId
        self.layoutAct = layoutAct
        self.chart = chart
        self.scripts = scripts
        self.hasToolbarEntries = hasToolbarEntries
        self.layoutPress = layoutPress
    }

    /// Starts listening, sets the toolbar entries and loads the saved scripts.
    public func start() {
        guard eventSink == nil else { return }
        eventSink = chart.pump.events.sink { [weak self] event in
            self?.handle(event)
        }
        chart.listen(ChartHostEventName.saveScripts)
        if layoutPress != nil {
            chart.listen(ChartHostEventName.itemPress)
        }
        if cellId != nil {
            ChartHostEventName.cellEvents.forEach { chart.listen($0) }
        }
        send(NenStrategyTesterAction.configure(customIndicators: hasToolbarEntries, strategiesButton: hasToolbarEntries))
        NenScriptKind.allCases.forEach(loadScripts)
    }

    /// Stops listening.
    public func stop() {
        guard eventSink != nil else { return }
        eventSink = nil
        chart.unlisten(ChartHostEventName.saveScripts)
        if layoutPress != nil {
            chart.unlisten(ChartHostEventName.itemPress)
        }
        if cellId != nil {
            ChartHostEventName.cellEvents.forEach { chart.unlisten($0) }
        }
    }

    /// Shows or hides the Layout button on the chart's toolbar; the call does nothing while the button already is as asked.
    public func setLayoutButtonShown(_ isShown: Bool) {
        guard isLayoutButtonShown != isShown else { return }
        isLayoutButtonShown = isShown
        send(NenStrategyTesterAction.setLayoutButtonShown(isShown: isShown))
    }

    private func handle(_ event: NenChartEvent) {
        let data = Data(event.payloadJson.utf8)
        switch event.name {
        case ChartHostEventName.saveScripts:
            if let payload = try? JSONDecoder().decode(SaveScriptsPayload.self, from: data) {
                saveScripts(payload)
            }
        case ChartHostEventName.itemPress:
            if let payload = try? JSONDecoder().decode(ItemPressPayload.self, from: data),
               payload.store == ChartHostCall.toolbarStore, payload.id == ChartHostCall.layoutItemId {
                layoutPress?(payload.anchor)
            }
        case ChartHostEventName.symbolChange, ChartHostEventName.datafeedChange, ChartHostEventName.periodChange:
            if let cellId, let layoutAct, let value = try? JSONDecoder().decode(NenJSON.self, from: data) {
                layoutAct(Self.update(cell: cellId, event: event.name, value: value))
            }
        default:
            break
        }
    }

    private static func update(cell: String, event: String, value: NenJSON) -> NenLayoutAction {
        switch event {
        case ChartHostEventName.symbolChange:
            return .updateCell(cellId: cell, symbol: value)
        case ChartHostEventName.periodChange:
            return .updateCell(cellId: cell, period: value)
        default:
            if case let .string(feed) = value {
                return .updateCell(cellId: cell, feed: feed)
            }
            return .updateCell(cellId: cell)
        }
    }

    private func send(_ action: some NenStoreAction) {
        guard let json = try? action.json() else { return }
        try? chart.chromeAct(kind: type(of: action).kind.rawValue, actionJson: json)
    }

    private func loadScripts(kind: NenScriptKind) {
        Task { [weak self] in
            guard let self, let saved = try? await scripts.scripts(kind: kind) else { return }
            send(NenPineInputsAction.loadScripts(kind: kind, scripts: saved))
        }
    }

    private func saveScripts(_ payload: SaveScriptsPayload) {
        Task { [weak self] in
            guard let self else { return }
            do {
                try await scripts.save(kind: payload.kind, scripts: payload.scripts)
                send(NenPineInputsAction.scriptsSaved)
            } catch {
                send(NenPineInputsAction.scriptsSaveFailed(message: describeHostFailure(error)))
            }
        }
    }
}
