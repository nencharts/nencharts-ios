import Combine
import Foundation
import QuartzCore
import UIKit

private enum LayoutHostEventName {
    static let saveLayout = "saveLayout"
    static let copyDrawings = "copyDrawings"
}

private struct RaisedEvent: Decodable {
    let name: String
    let payload: NenJSON
}

private struct SaveLayoutPayload: Decodable {
    let document: NenJSON
}

private struct DrawingsCopy: Decodable {
    let from: String
    let to: String
}

private struct CopyDrawingsPayload: Decodable {
    let copies: [DrawingsCopy]
}

@MainActor
private final class NenFrameTicker: NSObject {
    private static let msPerSecond = 1000.0
    private let onFrame: @MainActor (Double) -> Bool
    private var link: CADisplayLink?

    init(onFrame: @escaping @MainActor (Double) -> Bool) {
        self.onFrame = onFrame
    }

    func start() {
        guard link == nil else { return }
        let link = CADisplayLink(target: self, selector: #selector(fire(_:)))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
    }

    @objc private func fire(_ link: CADisplayLink) {
        if !onFrame(link.timestamp * Self.msPerSecond) {
            stop()
        }
    }
}

/// Runs a multi-chart layout: owns the layout store and one chart per visible, grown cell, saves the layout, keeps the Layout toolbar button and menu working, and links the charts as the layout's sync toggles say. Draw it with `NenTradingLayoutChrome`, or with `NenSplitView` when you draw the pieces yourself.
@MainActor
public final class NenTradingHost: ObservableObject {
    private static let minLinkedCharts = 2
    private static var nextLinkGroup: UInt32 = 0

    private let layoutHost: LayoutHost
    private let makeChart: (NenCellView, NenDrawingsPersistence) throws -> NenChartModel
    private let scripts: NenScriptsPersistence
    private let persistence: NenLayoutPersistence
    private let drawings: NenDrawingsPersistence
    private let hasToolbarEntries: Bool
    private let onError: (Error) -> Void
    private let linkGroup: UInt32
    private var frameTicker: NenFrameTicker?
    private var reduceMotionChange: AnyCancellable?
    private var charts: [String: NenChartModel] = [:]
    private var chartHosts: [String: NenTradingChartHost] = [:]
    private var readRevision: UInt64?
    private var linkedKey: String?
    private var isStarted = false

    /// The layout the host shows, or nil until the first read.
    @Published public private(set) var layout: NenLayoutModel?

    /// - Parameters:
    ///   - isDev: Starts a host with no valid key as an unlicensed one, which shows one cell and refuses splits, instead of failing.
    ///   - defaultTicker: The ticker a new cell starts on when the cell model has no symbol; nil keeps the layout's own default.
    ///   - animationSettleTime: How long, in milliseconds, the cells take to cover 95% of the way to a new placement; nil keeps the default of 150 and 0 makes the cells jump. It is 0 whatever this says while the system's Reduce Motion setting is on.
    ///   - makeChart: Creates the chart of a cell the first time the cell is visible and has grown into its rectangle, saving its drawings through the given `NenDrawingsPersistence`. Start it from the cell's `symbol`, `feed` and `period`, falling back to the app's own options while they are nil. Every chart should use the one datafeed of the app.
    ///   - scripts: Where custom scripts are saved. The default keeps them in memory.
    ///   - persistence: Where the layout is saved. The default keeps it in memory.
    ///   - drawings: Where the drawings are saved; copying drawings between cells reads and writes it. The default keeps them in memory.
    ///   - hasToolbarEntries: Whether each chart's toolbar lists the Strategies and Custom entries.
    ///   - onError: Receives every failure of the host: an action the layout store refused, a layout that cannot be read or decoded, a layout that cannot be loaded or saved, and a chart `makeChart` could not create. The default ignores them.
    /// - Throws: `TradingError` when neither the key `configureNenCharts` set nor the key the build carries is valid and `isDev` is not set.
    public init(
        isDev: Bool = false,
        defaultTicker: String? = nil,
        animationSettleTime: Double? = nil,
        makeChart: @escaping (NenCellView, NenDrawingsPersistence) throws -> NenChartModel,
        scripts: NenScriptsPersistence = NenMemoryScripts(),
        persistence: NenLayoutPersistence = NenMemoryLayout(),
        drawings: NenDrawingsPersistence = NenMemoryDrawings(),
        hasToolbarEntries: Bool = true,
        onError: @escaping (Error) -> Void = { _ in }
    ) throws {
        self.onError = onError
        layoutHost = try LayoutHost(dev: isDev)
        self.makeChart = makeChart
        self.scripts = scripts
        self.persistence = persistence
        self.drawings = drawings
        self.hasToolbarEntries = hasToolbarEntries
        linkGroup = Self.nextLinkGroup
        Self.nextLinkGroup += 1
        frameTicker = NenFrameTicker { [weak self] nowMs in
            guard let self, layout?.animating == true else { return false }
            act(.tick(nowMs: nowMs))
            return layout?.animating == true
        }
        reduceMotionChange = NotificationCenter.default
            .publisher(for: UIAccessibility.reduceMotionStatusDidChangeNotification)
            .sink { [weak self] _ in
                self?.act(.configure(reduceMotion: UIAccessibility.isReduceMotionEnabled))
            }
        act(.configure(
            animationSettleTime: animationSettleTime,
            defaultTicker: defaultTicker,
            reduceMotion: UIAccessibility.isReduceMotionEnabled
        ))
    }

    /// The chart of cell `id`, or nil while the cell is not visible or has not grown yet.
    public func chart(forCell id: String) -> NenChartModel? {
        charts[id]
    }

    /// The chart of the active cell, which the Trading pieces act on. While the active cell has no chart yet, it is the chart of the cell that was active before.
    public var activeChart: NenChartModel? {
        layout?.chromeCellId.flatMap { charts[$0] }
    }

    /// Sends `action` to the layout store, then delivers the events it raised and shows the change.
    public func act(_ action: NenLayoutAction) {
        do {
            try layoutHost.act(actionJson: action.json())
        } catch {
            onError(error)
        }
        drainEvents()
        refresh()
    }

    /// Loads the saved layout.
    public func start() {
        guard !isStarted else { return }
        isStarted = true
        chartHosts.values.forEach { $0.start() }
        if layout?.animating == true {
            frameTicker?.start()
        }
        Task { [weak self] in
            guard let self else { return }
            let loaded: Result<NenJSON?, Error>
            do {
                loaded = .success(try await persistence.loadLayout())
            } catch {
                loaded = .failure(error)
            }
            applyLoadedLayout(loaded)
        }
    }

    func applyLoadedLayout(_ loaded: Result<NenJSON?, Error>) {
        var document: NenJSON?
        switch loaded {
        case let .success(value):
            document = value
        case let .failure(error):
            onError(error)
        }
        act(.loadLayout(document: document ?? .null))
    }

    /// Stops the chart hosts.
    public func stop() {
        guard isStarted else { return }
        isStarted = false
        frameTicker?.stop()
        chartHosts.values.forEach { $0.stop() }
    }

    private func refresh() {
        let model: NenLayoutModel
        do {
            let revision = try layoutHost.revision()
            guard revision != readRevision else { return }
            model = try JSONDecoder().decode(NenLayoutModel.self, from: Data(try layoutHost.model().utf8))
            readRevision = revision
        } catch {
            onError(error)
            return
        }
        let created = retainCharts(of: model)
        layout = model
        if model.animating && isStarted {
            frameTicker?.start()
        }
        chartHosts.values.forEach { $0.setLayoutButtonShown(model.isMultiChartGranted) }
        linkCharts(of: model)
        for id in created {
            act(.setCellReady(cellId: id, ready: true))
        }
    }

    private func retainCharts(of model: NenLayoutModel) -> [String] {
        let present = Set(model.cells.map(\.id))
        var created: [String] = []
        for id in charts.keys where !present.contains(id) {
            chartHosts.removeValue(forKey: id)?.stop()
            charts.removeValue(forKey: id)
        }
        for cell in model.cells where cell.visible && cell.grown && charts[cell.id] == nil {
            let chart: NenChartModel
            do {
                chart = try makeChart(cell, drawings)
            } catch {
                onError(error)
                continue
            }
            let host = NenTradingChartHost(
                chart: chart, scripts: scripts, hasToolbarEntries: hasToolbarEntries,
                layoutPress: { [weak self] anchor in self?.toggleMenu(anchor: anchor) },
                cellId: cell.id,
                layoutAct: { [weak self] action in self?.act(action) }
            )
            charts[cell.id] = chart
            chartHosts[cell.id] = host
            created.append(cell.id)
            if isStarted {
                host.start()
            }
        }
        return created
    }

    private func toggleMenu(anchor: NenAnchorRect?) {
        act(.setMenuOpen(anchor: anchor, open: layout?.menu?.open != true))
    }

    private func drainEvents() {
        let raised: [RaisedEvent]
        do {
            raised = try JSONDecoder().decode([RaisedEvent].self, from: Data(try layoutHost.takeEvents().utf8))
        } catch {
            onError(error)
            return
        }
        for event in raised {
            guard let data = attempt({ try JSONEncoder().encode(event.payload) }) else { continue }
            switch event.name {
            case LayoutHostEventName.saveLayout:
                guard let payload = attempt({ try JSONDecoder().decode(SaveLayoutPayload.self, from: data) }) else { continue }
                Task { [persistence, onError] in
                    do {
                        try await persistence.saveLayout(document: payload.document)
                    } catch {
                        onError(error)
                    }
                }
            case LayoutHostEventName.copyDrawings:
                guard let payload = attempt({ try JSONDecoder().decode(CopyDrawingsPayload.self, from: data) }) else { continue }
                for copy in payload.copies {
                    Task { [drawings, onError] in
                        do {
                            let snapshots = try await drawings.load(key: copy.from)
                            try await drawings.save(key: copy.to, snapshots: snapshots)
                        } catch {
                            onError(error)
                        }
                    }
                }
            default:
                break
            }
        }
    }

    private func attempt<Value>(_ work: () throws -> Value) -> Value? {
        do {
            return try work()
        } catch {
            onError(error)
            return nil
        }
    }

    private func linkCharts(of model: NenLayoutModel) {
        let ids = model.cells.filter(\.visible).compactMap { charts[$0.id].flatMap { UInt64($0.chartId) } }
        let linked = ids.count >= Self.minLinkedCharts ? ids : []
        guard let linksJson = attempt({ try JSONEncoder().encode(model.links) }) else { return }
        let key = linked.map(String.init).joined(separator: ",") + String(decoding: linksJson, as: UTF8.self)
        guard key != linkedKey else { return }
        linkedKey = key
        do {
            try setChartLinks(group: linkGroup, chartIds: linked, linksJson: String(decoding: linksJson, as: UTF8.self))
        } catch {
            onError(error)
        }
    }
}
