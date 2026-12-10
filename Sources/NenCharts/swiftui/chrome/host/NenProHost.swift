import Combine
import Foundation

private enum ProHostEventName {
    static let openSettings = "openSettings"
    static let openDrawingSettings = "openDrawingSettings"
    static let saveSettings = "saveSettings"
    static let saveSettingsTemplate = "saveSettingsTemplate"
    static let deleteSettingsTemplate = "deleteSettingsTemplate"
    static let symbolSearch = "symbolSearch"
    static let setDatafeed = "setDatafeed"
    static let barTimestampRequest = "barTimestampRequest"
    static let all = [
        openSettings, openDrawingSettings, saveSettings, saveSettingsTemplate,
        deleteSettingsTemplate, symbolSearch, setDatafeed, barTimestampRequest,
    ]
}

private enum HostCall {
    static let getMarkets = "getMarkets"
    static let setDatafeed = "setDatafeed"
    static let setSymbol = "setSymbol"
    static let getBarTimestamp = "getBarTimestamp"
    static let feedKey = "feed"
    static let searchKey = "search"
    static let indexKey = "index"
    static let defaultSettingsTab = "symbol"
    static let saveFailedPrefix = "settings save failed: "
    static let nanosecondsPerMillisecond: UInt64 = 1_000_000
}

private struct OpenSettingsPayload: Decodable { let tab: String? }
private struct OpenDrawingSettingsPayload: Decodable { let id: String }
private struct SaveSettingsPayload: Decodable { let document: NenJSON }
private struct SaveTemplatePayload: Decodable { let name: String; let document: NenJSON }
private struct DeleteTemplatePayload: Decodable { let name: String }
private struct SymbolSearchPayload: Decodable { let feed: String; let search: String }
private struct SetDatafeedPayload: Decodable { let feed: String; let symbol: NenJSON }
private struct SetSymbolArgs: Encodable { let symbol: NenJSON }
private struct BarTimestampPayload: Decodable { let point: Int; let dataIndex: Double }

/// Answers what the Pro chrome stores ask of a host: opens the chart settings and drawing settings dialogs, saves the settings and their templates, searches the datafeeds for the symbol picker and, when the picker picks a market of another datafeed, sets the datafeed and then the symbol, and answers the drawing settings dialog's bar timestamp requests. `NenChartChrome` runs one; create one yourself only when you draw the pieces without it.
@MainActor
public final class NenProHost {
    /// Wait in milliseconds after the last keystroke before a non-empty search runs.
    public static let searchDebounceMilliseconds: UInt64 = 250

    private let chart: NenChartModel
    private let settings: NenSettingsPersistence
    private var feeds: [NenFeedEntry]
    private var eventSink: AnyCancellable?
    private var searchTask: Task<Void, Never>?

    /// - Parameters:
    ///   - chart: The chart whose Pro stores to serve.
    ///   - feeds: The datafeeds the symbol picker lists; the symbol button stays disabled while it is empty.
    ///   - settings: Where chart settings and templates are saved. The default keeps them in memory.
    public init(chart: NenChartModel, feeds: [NenFeedEntry] = [], settings: NenSettingsPersistence = NenMemorySettings()) {
        self.chart = chart
        self.feeds = feeds
        self.settings = settings
    }

    /// Starts listening and publishes the feeds, an empty favourites list that lasts for the session, and the saved templates.
    public func start() {
        guard eventSink == nil else { return }
        eventSink = chart.pump.events.sink { [weak self] event in
            self?.handle(event)
        }
        ProHostEventName.all.forEach { chart.listen($0) }
        publishFeeds()
        send(NenSymbolPickerAction.setFavourites(entries: []))
        loadTemplates()
    }

    /// Stops listening.
    public func stop() {
        guard eventSink != nil else { return }
        eventSink = nil
        searchTask?.cancel()
        ProHostEventName.all.forEach { chart.unlisten($0) }
    }

    /// Replaces the datafeeds the symbol picker lists.
    public func setFeeds(_ feeds: [NenFeedEntry]) {
        self.feeds = feeds
        publishFeeds()
    }

    private func handle(_ event: NenChartEvent) {
        switch event.name {
        case ProHostEventName.openSettings:
            decode(OpenSettingsPayload.self, event) { send(NenChartSettingsAction.open(tab: $0.tab ?? HostCall.defaultSettingsTab)) }
        case ProHostEventName.openDrawingSettings:
            decode(OpenDrawingSettingsPayload.self, event) { send(NenDrawingSettingsAction.open(id: $0.id)) }
        case ProHostEventName.saveSettings:
            decode(SaveSettingsPayload.self, event, save)
        case ProHostEventName.saveSettingsTemplate:
            decode(SaveTemplatePayload.self, event, saveTemplate)
        case ProHostEventName.deleteSettingsTemplate:
            decode(DeleteTemplatePayload.self, event, deleteTemplate)
        case ProHostEventName.symbolSearch:
            decode(SymbolSearchPayload.self, event, scheduleSearch)
        case ProHostEventName.setDatafeed:
            decode(SetDatafeedPayload.self, event, setDatafeed)
        case ProHostEventName.barTimestampRequest:
            decode(BarTimestampPayload.self, event, answerBarTimestamp)
        default:
            break
        }
    }

    private func decode<Payload: Decodable>(_ type: Payload.Type, _ event: NenChartEvent, _ run: (Payload) -> Void) {
        guard let payload = try? JSONDecoder().decode(type, from: Data(event.payloadJson.utf8)) else { return }
        run(payload)
    }

    private func send(_ action: some NenStoreAction) {
        guard let json = try? action.json() else { return }
        try? chart.chromeAct(kind: type(of: action).kind.rawValue, actionJson: json)
    }

    private func publishFeeds() {
        send(NenSymbolPickerAction.configure(feeds: feeds))
        send(NenToolbarAction.setSymbolPicker(available: !feeds.isEmpty))
    }

    private func loadTemplates() {
        Task { [weak self] in
            guard let self else { return }
            do {
                send(NenChartSettingsAction.loadTemplates(templates: try await settings.templates()))
            } catch {
                send(NenChartSettingsAction.setSaveError(message: describeHostFailure(error)))
            }
        }
    }

    private func save(_ payload: SaveSettingsPayload) {
        Task { [weak self] in
            guard let self else { return }
            do {
                try await settings.save(document: payload.document)
            } catch {
                send(NenChartSettingsAction.setSaveError(message: HostCall.saveFailedPrefix + describeHostFailure(error)))
            }
        }
    }

    private func saveTemplate(_ payload: SaveTemplatePayload) {
        changeTemplates { try await $0.saveTemplate(name: payload.name, document: payload.document) }
    }

    private func deleteTemplate(_ payload: DeleteTemplatePayload) {
        changeTemplates { try await $0.deleteTemplate(name: payload.name) }
    }

    private func changeTemplates(_ change: @escaping (NenSettingsPersistence) async throws -> Void) {
        Task { [weak self] in
            guard let self else { return }
            do {
                try await change(settings)
            } catch {
                send(NenChartSettingsAction.setSaveError(message: describeHostFailure(error)))
                loadTemplates()
            }
        }
    }

    private func scheduleSearch(_ payload: SymbolSearchPayload) {
        searchTask?.cancel()
        let delay = payload.search.isEmpty ? 0 : Self.searchDebounceMilliseconds
        searchTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: delay * HostCall.nanosecondsPerMillisecond)
            guard !Task.isCancelled, let self else { return }
            await search(feed: payload.feed, text: payload.search)
        }
    }

    private func search(feed: String, text: String) async {
        var args = [HostCall.feedKey: feed]
        if !text.isEmpty {
            args[HostCall.searchKey] = text
        }
        do {
            let json = try await chart.call(HostCall.getMarkets, argsJson: Self.json(of: args))
            let markets = try JSONDecoder().decode([NenMarketEntry].self, from: Data(json.utf8))
            send(NenSymbolPickerAction.searchResults(feed: feed, markets: markets, search: text))
        } catch {
            send(NenSymbolPickerAction.searchFailed(feed: feed, message: describeHostFailure(error), search: text))
        }
    }

    private func setDatafeed(_ payload: SetDatafeedPayload) {
        Task { [weak self] in
            guard let self else { return }
            _ = try? await chart.call(HostCall.setDatafeed, argsJson: Self.json(of: [HostCall.feedKey: payload.feed]))
            guard let symbolArgs = try? JSONEncoder().encode(SetSymbolArgs(symbol: payload.symbol)) else { return }
            _ = try? await chart.call(HostCall.setSymbol, argsJson: String(decoding: symbolArgs, as: UTF8.self))
        }
    }

    private func answerBarTimestamp(_ payload: BarTimestampPayload) {
        Task { [weak self] in
            guard let self else { return }
            let json = try? await chart.call(HostCall.getBarTimestamp, argsJson: Self.json(of: [HostCall.indexKey: payload.dataIndex]))
            var timestamp: Double?
            if let json, let value = try? JSONDecoder().decode(NenJSON.self, from: Data(json.utf8)), case let .number(milliseconds) = value {
                timestamp = milliseconds
            }
            send(NenDrawingSettingsAction.barTimestamp(dataIndex: payload.dataIndex, point: payload.point, timestamp: timestamp))
        }
    }

    private static func json(of args: [String: Any]) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: args) else { return "{}" }
        return String(decoding: data, as: UTF8.self)
    }
}
