import Foundation
import NenChartsChrome

/// A sweep row summed over symbols.
public struct NenAggregateRow: Codable, Equatable, Sendable {
    /// Position of the row in the sweep's run order.
    public let index: Int
    /// The input values of the combination.
    public let inputs: NenInputs
    /// Rank of the combination, or `null` when it was not ranked.
    public let rank: Int?
    /// Score of the combination across symbols, or `null` when it has none.
    public let score: Double?
    /// Index of the walk-forward window the row belongs to.
    public let windowIndex: Int

    public init(index: Int, inputs: NenInputs, rank: Int? = nil, score: Double? = nil, windowIndex: Int) {
        self.index = index
        self.inputs = inputs
        self.rank = rank
        self.score = score
        self.windowIndex = windowIndex
    }
}

/// One label along a heatmap axis.
public struct NenAxisLabel: Codable, Equatable, Sendable {
    /// Whether the label is drawn; long axes draw only the first and last.
    public let shown: Bool
    /// The axis value as text.
    public let text: String

    public init(shown: Bool, text: String) {
        self.shown = shown
        self.text = text
    }
}

/// Performance metrics by key; null where a metric is undefined.
public typealias NenBacktestMetrics = [String: NenJSON]

/// A strategy input or backtest setting value.
public enum NenBacktestParam: Codable, Equatable, Sendable {
    /// A numeric value.
    case number(Double)
    /// A true or false value.
    case flag(Bool)
    /// A text value.
    case text(String)

    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let value = try? c.decode(Double.self) {
            self = .number(value)
            return
        }
        if let value = try? c.decode(Bool.self) {
            self = .flag(value)
            return
        }
        if let value = try? c.decode(String.self) {
            self = .text(value)
            return
        }
        throw DecodingError.typeMismatch(NenBacktestParam.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "no variant matches"))
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .number(let value):
            try c.encode(value)
        case .flag(let value):
            try c.encode(value)
        case .text(let value):
            try c.encode(value)
        }
    }
}

/// Time range a backtest trades over.
public struct NenBacktestRange: Codable, Equatable, Sendable {
    /// Start of the range in milliseconds since the Unix epoch.
    public let from: Double
    /// End of the range in milliseconds since the Unix epoch.
    public let to: Double

    public init(from: Double, to: Double) {
        self.from = from
        self.to = to
    }
}

/// Direction of a signed value: `up` for a gain, `down` for a loss.
public enum NenCellTone: String, Codable, Equatable, Sendable, CaseIterable {
    /// A gain.
    case up
    /// A loss.
    case down
}

/// One cell of the layout.
public struct NenCellView: Codable, Equatable, Sendable {
    /// Whether the cell is the active one, which the toolbars act on.
    public let active: Bool
    /// The key the cell saves its drawings under, or `null` while the cell has no symbol.
    public let drawingsKey: String?
    /// Id of the datafeed the cell's symbol belongs to, or `null` while the host's default applies.
    public let feed: String?
    /// Whether the cell has grown into its rectangle; a new cell is `false` until its first chase ends, then stays `true`. Hosts create the cell's chart once it is `true`.
    public let grown: Bool
    /// Identifier of the cell.
    public let id: String
    /// Number from 1 in reading order, top to bottom then left to right; shown on the cell once the layout has several.
    public let number: Int
    /// The cell's period, or `null` while the host's default applies.
    public let period: NenJSON?
    /// Where the cell sits, as fractions of the layout view.
    public let rect: NenRect
    /// Whether the cell saves the drawings of its symbol; with the drawings link on, only the first cell on a symbol does.
    public let savesDrawings: Bool
    /// The cell's saved chart settings, or `null` while none are saved.
    public let settings: NenJSON?
    /// The cell's symbol, or `null` while the host's default applies.
    public let symbol: NenJSON?
    /// Whether the cell is shown; on a phone only the active cell is.
    public let visible: Bool

    public init(active: Bool, drawingsKey: String? = nil, feed: String? = nil, grown: Bool, id: String, number: Int, period: NenJSON? = nil, rect: NenRect, savesDrawings: Bool, settings: NenJSON? = nil, symbol: NenJSON? = nil, visible: Bool) {
        self.active = active
        self.drawingsKey = drawingsKey
        self.feed = feed
        self.grown = grown
        self.id = id
        self.number = number
        self.period = period
        self.rect = rect
        self.savesDrawings = savesDrawings
        self.settings = settings
        self.symbol = symbol
        self.visible = visible
    }
}

/// One backtest run kept on the chart.
public struct NenChartRun: Codable, Equatable, Sendable {
    /// Unique run id.
    public let id: String
    /// The inputs the run used.
    public let inputs: NenInputs
    /// Who started the run.
    public let origin: NenRunOrigin
    /// The run's state.
    public let state: NenResultsState
    /// Title of the run.
    public let title: String

    public init(id: String, inputs: NenInputs, origin: NenRunOrigin, state: NenResultsState, title: String) {
        self.id = id
        self.inputs = inputs
        self.origin = origin
        self.state = state
        self.title = title
    }
}

/// Arguments of the Pine source check.
public struct NenCheckPineArgs: Codable, Equatable, Sendable {
    /// Pine script source text to check.
    public let source: String

    public init(source: String) {
        self.source = source
    }
}

public enum NenCommand: Codable, Equatable, Sendable {
    case requireTradingTier(args: NenTradingFeatureArgs)
    case setBacktestTrades(args: NenSetBacktestTradesArgs)
    case clearBacktestTrades(args: NenIdArgs)

    private enum CodingKeys: String, CodingKey {
        case name
        case args
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        switch try c.decode(String.self, forKey: .name) {
        case "requireTradingTier":
            self = .requireTradingTier(args: try c.decode(NenTradingFeatureArgs.self, forKey: .args))
        case "setBacktestTrades":
            self = .setBacktestTrades(args: try c.decode(NenSetBacktestTradesArgs.self, forKey: .args))
        case "clearBacktestTrades":
            self = .clearBacktestTrades(args: try c.decode(NenIdArgs.self, forKey: .args))
        default:
            throw DecodingError.dataCorruptedError(forKey: .name, in: c, debugDescription: "unknown name")
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .requireTradingTier(let args):
            try c.encode("requireTradingTier", forKey: .name)
            try c.encode(args, forKey: .args)
        case .setBacktestTrades(let args):
            try c.encode("setBacktestTrades", forKey: .name)
            try c.encode(args, forKey: .args)
        case .clearBacktestTrades(let args):
            try c.encode("clearBacktestTrades", forKey: .name)
            try c.encode(args, forKey: .args)
        }
    }
}

/// A saved custom script with its display title.
public struct NenCustomScriptEntry: Codable, Equatable, Sendable {
    /// Catalogue name of the script.
    public let name: String
    /// Label from the indicator catalogue, or the name when the catalogue has none.
    public let title: String

    public init(name: String, title: String) {
        self.name = name
        self.title = title
    }
}

/// A table the data table view draws.
public struct NenDataTable: Codable, Equatable, Sendable {
    /// Columns in display order.
    public let columns: [NenTableColumn]
    /// Unique table id.
    public let id: String
    /// Whether pressing a row selects it.
    public let isSelectable: Bool
    /// Text of the next page button.
    public let nextLabel: String
    /// Which page shows.
    public let pager: NenPager
    /// Text of the previous page button.
    public let prevLabel: String
    /// Rows of the shown page.
    public let rows: [NenTableRow]
    /// Key of the selected row, or unset.
    public let selectedRow: String?
    /// The sorted column, or unset when the table cannot be sorted.
    public let sort: NenSortState?

    public init(columns: [NenTableColumn], id: String, isSelectable: Bool, nextLabel: String, pager: NenPager, prevLabel: String, rows: [NenTableRow], selectedRow: String? = nil, sort: NenSortState? = nil) {
        self.columns = columns
        self.id = id
        self.isSelectable = isSelectable
        self.nextLabel = nextLabel
        self.pager = pager
        self.prevLabel = prevLabel
        self.rows = rows
        self.selectedRow = selectedRow
        self.sort = sort
    }
}

/// One step of a route from the root to a split.
public enum NenDividerStep: String, Codable, Equatable, Sendable, CaseIterable {
    /// Into the left or top child.
    case first
    /// Into the right or bottom child.
    case second
}

/// A divider and the area it divides.
public struct NenDividerView: Codable, Equatable, Sendable {
    /// Whether the divider's children sit side by side or one above the other.
    public let orientation: NenSplitOrientation
    /// The area the split covers.
    public let parent: NenRect
    /// Route from the root to the split this divider belongs to; empty for the root.
    public let path: [NenDividerStep]
    /// Share of the area the first child takes.
    public let ratio: Double

    public init(orientation: NenSplitOrientation, parent: NenRect, path: [NenDividerStep], ratio: Double) {
        self.orientation = orientation
        self.parent = parent
        self.path = path
        self.ratio = ratio
    }
}

/// One cell of a heatmap.
public struct NenHeatmapCell: Codable, Equatable, Sendable {
    /// Position on the colour scale from -1 (full loss colour) through 0 (neutral) to 1 (full gain colour); 0 for a cell with no result.
    public let intensity: Double
    /// Whether the combination was ranked; an unranked cell is drawn faded.
    public let isRanked: Bool
    /// What the cell holds.
    public let kind: NenHeatmapCellKind
    /// Text of the cell's tooltip.
    public let tooltip: String

    public init(intensity: Double, isRanked: Bool, kind: NenHeatmapCellKind, tooltip: String) {
        self.intensity = intensity
        self.isRanked = isRanked
        self.kind = kind
        self.tooltip = tooltip
    }
}

/// What a heatmap cell holds.
public enum NenHeatmapCellKind: String, Codable, Equatable, Sendable, CaseIterable {
    /// A result.
    case value
    /// A combination the search did not try.
    case untried
    /// A combination with no result.
    case empty
}

/// A heatmap of one metric over two swept inputs.
public struct NenHeatmapModel: Codable, Equatable, Sendable {
    /// Cells by row, top row first.
    public let cells: [[NenHeatmapCell]]
    /// Swept inputs the axes can show.
    public let inputNames: [String]
    /// Highest metric value, the gain end of the colour scale.
    public let max: Double
    /// `max` formatted.
    public let maxText: String
    /// Metric key the cells show.
    public let metric: String
    /// Display label of the metric.
    public let metricLabel: String
    /// Lowest metric value, the loss end of the colour scale.
    public let min: Double
    /// `min` formatted.
    public let minText: String
    /// Labels along the horizontal axis.
    public let xLabels: [NenAxisLabel]
    /// Input on the horizontal axis.
    public let xName: String
    /// Labels along the vertical axis.
    public let yLabels: [NenAxisLabel]
    /// Input on the vertical axis.
    public let yName: String

    public init(cells: [[NenHeatmapCell]], inputNames: [String], max: Double, maxText: String, metric: String, metricLabel: String, min: Double, minText: String, xLabels: [NenAxisLabel], xName: String, yLabels: [NenAxisLabel], yName: String) {
        self.cells = cells
        self.inputNames = inputNames
        self.max = max
        self.maxText = maxText
        self.metric = metric
        self.metricLabel = metricLabel
        self.min = min
        self.minText = minText
        self.xLabels = xLabels
        self.xName = xName
        self.yLabels = yLabels
        self.yName = yName
    }
}

/// A tab the host adds and draws itself.
public struct NenHostTab: Codable, Equatable, Sendable {
    /// Unique tab id.
    public let id: String
    /// Text of the tab.
    public let label: String

    public init(id: String, label: String) {
        self.id = id
        self.label = label
    }
}

/// An id argument.
public struct NenIdArgs: Codable, Equatable, Sendable {
    /// The id.
    public let id: String

    public init(id: String) {
        self.id = id
    }
}

/// Input values by input name, kept in the order the host wrote them.
public typealias NenInputs = [String: NenBacktestParam]

/// What the multi-chart layout shows.
public struct NenLayoutModel: Codable, Equatable, Sendable {
    /// Id of the cell the toolbars act on.
    public let activeCellId: String
    /// Whether any cell is still sliding toward its place; while it is, the host sends `tick` once per display frame and reads the model again.
    public let animating: Bool
    /// Whether one more cell can be added.
    public let canSplit: Bool
    /// The cells that show, in tree order.
    public let cells: [NenCellView]
    /// The cell whose chart the chrome acts on: the active cell once the host reports its chart ready with `setCellReady`, otherwise the cell the chrome followed before while its chart stays ready; `null` while neither is.
    public let chromeCellId: String?
    /// A draggable divider for each split; empty on a phone and while the licence tier shows one cell.
    public let dividers: [NenDividerView]
    /// Whether the layout shows more than one cell.
    public let hasSeveralCells: Bool
    /// Whether the licence tier grants several cells (any tier does); while it does not, one cell shows and splits are refused.
    public let isMultiChartGranted: Bool
    /// Whether the view is narrower than a phone's maximum width.
    public let isPhone: Bool
    /// The sync links and whether each is on.
    public let links: NenSyncLinks
    /// The layout picker menu; its items are headings, split and close entries, the preset counts and the sync links. `null` while the licence tier does not grant several cells.
    public let menu: NenMenuModel?
    /// The floating cell switcher a phone shows, one button per cell in number order; empty off a phone and while there is one cell. Choosing a button sends `activateCell` with its id.
    public let switcher: [NenItem]

    public init(activeCellId: String, animating: Bool, canSplit: Bool, cells: [NenCellView], chromeCellId: String? = nil, dividers: [NenDividerView], hasSeveralCells: Bool, isMultiChartGranted: Bool, isPhone: Bool, links: NenSyncLinks, menu: NenMenuModel? = nil, switcher: [NenItem]) {
        self.activeCellId = activeCellId
        self.animating = animating
        self.canSplit = canSplit
        self.cells = cells
        self.chromeCellId = chromeCellId
        self.dividers = dividers
        self.hasSeveralCells = hasSeveralCells
        self.isMultiChartGranted = isMultiChartGranted
        self.isPhone = isPhone
        self.links = links
        self.menu = menu
        self.switcher = switcher
    }
}

/// One formatted metric, as an Overview tile shows it.
public struct NenMetricItem: Codable, Equatable, Sendable {
    /// Metric key, such as `netprofit`.
    public let key: String
    /// Display label, such as `Net profit`.
    public let label: String
    /// Formatted value; money metrics with a percent form carry it in parentheses.
    public let text: String
    /// `up` or `down` for a signed result such as net profit; unset otherwise.
    public let tone: NenCellTone?

    public init(key: String, label: String, text: String, tone: NenCellTone? = nil) {
        self.key = key
        self.label = label
        self.text = text
        self.tone = tone
    }
}

/// The Monte Carlo tab.
public struct NenMonteCarloPanel: Codable, Equatable, Sendable {
    /// Hint beside the button, or unset.
    public let hint: String?
    /// Editable simulation options: simulations, seed, loss level and drawdown level. A field left empty uses the engine default.
    public let options: [NenRow]
    /// Height of the view box the paths are drawn in.
    public let pathsHeight: Double
    /// Width of the view box the paths are drawn in.
    public let pathsWidth: Double
    /// Button that runs a simulation; pressing it sends `runMonteCarlo`.
    public let runButton: NenButtonModel
    /// Results, one per range simulated.
    public let sections: [NenMonteCarloSection]

    public init(hint: String? = nil, options: [NenRow], pathsHeight: Double, pathsWidth: Double, runButton: NenButtonModel, sections: [NenMonteCarloSection]) {
        self.hint = hint
        self.options = options
        self.pathsHeight = pathsHeight
        self.pathsWidth = pathsWidth
        self.runButton = runButton
        self.sections = sections
    }
}

/// The result of one Monte Carlo simulation.
public struct NenMonteCarloResult: Codable, Equatable, Sendable {
    /// Share of paths that reached the drawdown level, from 0 to 1.
    public let drawdownChance: Double
    /// Final equity percentiles.
    public let finalEquity: NenPercentiles
    /// Share of paths that ended in a loss, from 0 to 1.
    public let lossChance: Double
    /// Max drawdown percentiles.
    public let maxDrawdown: NenPercentiles
    /// Max drawdown percentiles as a percentage of capital.
    public let maxDrawdownPercent: NenPercentiles
    /// Net profit percentiles.
    public let netProfit: NenPercentiles
    /// Net profit percentiles as a percentage of capital.
    public let netProfitPercent: NenPercentiles
    /// Equity of each sampled path.
    public let paths: [[Double]]
    /// Seed of the random generator.
    public let seed: Int
    /// Number of simulated paths.
    public let simulations: Int
    /// Number of trades resampled.
    public let trades: Int
    /// A warning about the simulation, or `null` for none.
    public let warning: String?

    public init(drawdownChance: Double, finalEquity: NenPercentiles, lossChance: Double, maxDrawdown: NenPercentiles, maxDrawdownPercent: NenPercentiles, netProfit: NenPercentiles, netProfitPercent: NenPercentiles, paths: [[Double]], seed: Int, simulations: Int, trades: Int, warning: String? = nil) {
        self.drawdownChance = drawdownChance
        self.finalEquity = finalEquity
        self.lossChance = lossChance
        self.maxDrawdown = maxDrawdown
        self.maxDrawdownPercent = maxDrawdownPercent
        self.netProfit = netProfit
        self.netProfitPercent = netProfitPercent
        self.paths = paths
        self.seed = seed
        self.simulations = simulations
        self.trades = trades
        self.warning = warning
    }
}

/// One Monte Carlo result.
public struct NenMonteCarloSection: Codable, Equatable, Sendable {
    /// Chances, seed and simulation count.
    public let items: [NenMetricItem]
    /// Which result this is.
    public let key: NenMonteCarloSectionKey
    /// Equity paths as polyline points (`x,y x,y ...`) in a view box of `paths_width` by `paths_height`.
    public let paths: [String]
    /// Percentiles of each measure.
    public let table: NenDataTable
    /// Title, or unset for the run.
    public let title: String?
    /// A warning about the simulation, or unset.
    public let warning: String?

    public init(items: [NenMetricItem], key: NenMonteCarloSectionKey, paths: [String], table: NenDataTable, title: String? = nil, warning: String? = nil) {
        self.items = items
        self.key = key
        self.paths = paths
        self.table = table
        self.title = title
        self.warning = warning
    }
}

/// Which Monte Carlo result a section shows.
public enum NenMonteCarloSectionKey: String, Codable, Equatable, Sendable, CaseIterable {
    /// The shown run.
    case run
    /// The in-sample range of a sweep row.
    case inSample
    /// The out-of-sample range of a sweep row.
    case outOfSample
}

/// The Monte Carlo results of a run or a sweep row.
public struct NenMonteCarloState: Codable, Equatable, Sendable {
    /// Why the simulation failed, or `null`.
    public let error: String?
    /// In-sample result of a sweep row, or `null`.
    public let inSample: NenMonteCarloResult?
    /// Out-of-sample result of a sweep row, or `null`.
    public let outOfSample: NenMonteCarloResult?
    /// Result for the shown run, or `null`.
    public let run: NenMonteCarloResult?
    /// Where the simulation stands.
    public let status: NenRunStatus2

    public init(error: String? = nil, inSample: NenMonteCarloResult? = nil, outOfSample: NenMonteCarloResult? = nil, run: NenMonteCarloResult? = nil, status: NenRunStatus2 = .idle) {
        self.error = error
        self.inSample = inSample
        self.outOfSample = outOfSample
        self.run = run
        self.status = status
    }

    private enum CodingKeys: String, CodingKey {
        case error
        case inSample
        case outOfSample
        case run
        case status
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.error = try c.decodeIfPresent(String.self, forKey: .error)
        self.inSample = try c.decodeIfPresent(NenMonteCarloResult.self, forKey: .inSample)
        self.outOfSample = try c.decodeIfPresent(NenMonteCarloResult.self, forKey: .outOfSample)
        self.run = try c.decodeIfPresent(NenMonteCarloResult.self, forKey: .run)
        self.status = try c.decodeIfPresent(NenRunStatus2.self, forKey: .status) ?? .idle
    }
}

/// Which page of a table shows.
public struct NenPager: Codable, Equatable, Sendable {
    /// Index of the shown page, from 0.
    public let page: Int
    /// Number of pages, at least 1.
    public let pageCount: Int
    /// Number of rows over all pages.
    public let total: Int

    public init(page: Int, pageCount: Int, total: Int) {
        self.page = page
        self.pageCount = pageCount
        self.total = total
    }
}

/// Percentiles of a simulated measure.
public struct NenPercentiles: Codable, Equatable, Sendable {
    /// 25th percentile.
    public let p25: Double
    /// 5th percentile.
    public let p5: Double
    /// 50th percentile.
    public let p50: Double
    /// 75th percentile.
    public let p75: Double
    /// 95th percentile.
    public let p95: Double

    public init(p25: Double, p5: Double, p50: Double, p75: Double, p95: Double) {
        self.p25 = p25
        self.p5 = p5
        self.p50 = p50
        self.p75 = p75
        self.p95 = p95
    }
}

/// Notes of one input row: its help text, its error and the line it shares.
public struct NenPineInputField: Codable, Equatable, Sendable {
    /// Error shown next to the field, or `null`.
    public let error: String?
    /// Tooltip text of the input, when the script gave one.
    public let help: String?
    /// Name of the line the row shares with the adjacent rows of the same name, or `null` when it has a line to itself.
    public let inline: String?
    /// Id of the row the notes belong to.
    public let row: String

    public init(error: String? = nil, help: String? = nil, inline: String? = nil, row: String) {
        self.error = error
        self.help = help
        self.inline = inline
        self.row = row
    }
}

/// What the Pine inputs panel and the script editor show.
public struct NenPineInputsModel: Codable, Equatable, Sendable {
    /// Saved custom indicators.
    public let customIndicators: [NenCustomScriptEntry]
    /// Saved custom strategies.
    public let customStrategies: [NenCustomScriptEntry]
    /// The script editor.
    public let editor: NenScriptEditorModel
    /// Text of a failure that belongs to no single field, or `null`.
    public let error: String?
    /// One entry per input row, in the order the rows show.
    public let fields: [NenPineInputField]
    /// Whether the panel is open: it is while a script's inputs are being edited.
    public let isOpen: Bool
    /// The script's inputs, one section per group in script order, empty while closed. Row ids are `pine-input-` followed by the input's position; a timeframe input is a select, a symbol input is text.
    public let sections: [NenSection]
    /// Panel title: the indicator's label, or its name when it has none; empty while closed.
    public let title: String

    public init(customIndicators: [NenCustomScriptEntry], customStrategies: [NenCustomScriptEntry], editor: NenScriptEditorModel, error: String? = nil, fields: [NenPineInputField], isOpen: Bool, sections: [NenSection], title: String) {
        self.customIndicators = customIndicators
        self.customStrategies = customStrategies
        self.editor = editor
        self.error = error
        self.fields = fields
        self.isOpen = isOpen
        self.sections = sections
        self.title = title
    }

    private enum CodingKeys: String, CodingKey {
        case customIndicators = "custom_indicators"
        case customStrategies = "custom_strategies"
        case editor
        case error
        case fields
        case isOpen = "is_open"
        case sections
        case title
    }
}

/// Unit of the profit and loss value on the position line.
public enum NenPnlMode: String, Codable, Equatable, Sendable, CaseIterable {
    /// Account currency.
    case money
    /// Price distance from the entry in ticks.
    case ticks
    /// Price distance from the entry as a percentage of the entry price.
    case percent
}

/// How far a backtest run has come.
public struct NenProgress: Codable, Equatable, Sendable {
    /// Bars processed so far.
    public let bars: Double
    /// Bars the run will process in all.
    public let expected: Double

    public init(bars: Double, expected: Double) {
        self.bars = bars
        self.expected = expected
    }
}

/// How a strategy sizes its orders.
public enum NenQtyType: String, Codable, Equatable, Sendable, CaseIterable {
    /// A fixed number of contracts or units.
    case fixed
    /// An amount of account currency.
    case cash
    /// A percentage of the account's equity.
    case percentOfEquity
}

public enum NenQuery: Codable, Equatable, Sendable {
    case getStrategyReport(args: NenIdArgs)
    case checkPine(args: NenCheckPineArgs)
    case getStrategySweep(args: NenStrategySweepArgs)
    case getStrategySource(args: NenStrategySourceArgs)

    private enum CodingKeys: String, CodingKey {
        case name
        case args
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        switch try c.decode(String.self, forKey: .name) {
        case "getStrategyReport":
            self = .getStrategyReport(args: try c.decode(NenIdArgs.self, forKey: .args))
        case "checkPine":
            self = .checkPine(args: try c.decode(NenCheckPineArgs.self, forKey: .args))
        case "getStrategySweep":
            self = .getStrategySweep(args: try c.decode(NenStrategySweepArgs.self, forKey: .args))
        case "getStrategySource":
            self = .getStrategySource(args: try c.decode(NenStrategySourceArgs.self, forKey: .args))
        default:
            throw DecodingError.dataCorruptedError(forKey: .name, in: c, debugDescription: "unknown name")
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .getStrategyReport(let args):
            try c.encode("getStrategyReport", forKey: .name)
            try c.encode(args, forKey: .args)
        case .checkPine(let args):
            try c.encode("checkPine", forKey: .name)
            try c.encode(args, forKey: .args)
        case .getStrategySweep(let args):
            try c.encode("getStrategySweep", forKey: .name)
            try c.encode(args, forKey: .args)
        case .getStrategySource(let args):
            try c.encode("getStrategySource", forKey: .name)
            try c.encode(args, forKey: .args)
        }
    }
}

/// A rectangle as fractions of the whole layout view.
public struct NenRect: Codable, Equatable, Sendable {
    /// Height, 0 to 1.
    public let height: Double
    /// Left edge, 0 to 1.
    public let left: Double
    /// Top edge, 0 to 1.
    public let top: Double
    /// Width, 0 to 1.
    public let width: Double

    public init(height: Double, left: Double, top: Double, width: Double) {
        self.height = height
        self.left = left
        self.top = top
        self.width = width
    }
}

/// What the backtest results panel shows.
public struct NenResultsPanelModel: Codable, Equatable, Sendable {
    /// Id of the shown tab, or unset when no tab is available.
    public let activeTab: String?
    /// Symbols the sweep failed on and its warnings.
    public let failedLines: [String]
    /// Heatmap of the Sweep tab.
    public let heatmap: NenHeatmapModel?
    /// Content of the Monte Carlo tab.
    public let monteCarlo: NenMonteCarloPanel?
    /// Line of the Sweep tab that says how the sweep searched.
    public let searchLine: String?
    /// Selectors of the Sweep tab: window, then symbol.
    public let selectors: [NenSelectorModel]
    /// Button on the Runs tab that opens the sweep results; pressing it sends `showSweep`.
    public let showSweep: NenButtonModel?
    /// Long and short metrics of the Long / Short tab.
    public let split: [NenSplitItem]?
    /// Strategy indicators whose reports the panel tracks.
    public let strategyReports: [NenStrategyReportEntry]
    /// Metric tiles of the Overview and Walk-forward tabs.
    public let summary: [NenMetricItem]?
    /// Table of the Trades, Runs, Sweep and Walk-forward tabs.
    public let table: NenDataTable?
    /// Tabs in display order.
    public let tabs: [NenResultsTabModel]

    public init(activeTab: String? = nil, failedLines: [String], heatmap: NenHeatmapModel? = nil, monteCarlo: NenMonteCarloPanel? = nil, searchLine: String? = nil, selectors: [NenSelectorModel], showSweep: NenButtonModel? = nil, split: [NenSplitItem]? = nil, strategyReports: [NenStrategyReportEntry], summary: [NenMetricItem]? = nil, table: NenDataTable? = nil, tabs: [NenResultsTabModel]) {
        self.activeTab = activeTab
        self.failedLines = failedLines
        self.heatmap = heatmap
        self.monteCarlo = monteCarlo
        self.searchLine = searchLine
        self.selectors = selectors
        self.showSweep = showSweep
        self.split = split
        self.strategyReports = strategyReports
        self.summary = summary
        self.table = table
        self.tabs = tabs
    }
}

/// What a backtest report holds that the results panel shows.
public struct NenResultsReport: Codable, Equatable, Sendable {
    /// Closed trades, oldest first.
    public let closed: [NenTrade]
    /// The report's metrics by key.
    public let metrics: [String: NenJSON]
    /// Trades still open.
    public let open: [NenTrade]

    public init(closed: [NenTrade] = [], metrics: [String: NenJSON] = [:], open: [NenTrade] = []) {
        self.closed = closed
        self.metrics = metrics
        self.open = open
    }

    private enum CodingKeys: String, CodingKey {
        case closed
        case metrics
        case open
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.closed = try c.decodeIfPresent([NenTrade].self, forKey: .closed) ?? []
        self.metrics = try c.decodeIfPresent([String: NenJSON].self, forKey: .metrics) ?? [:]
        self.open = try c.decodeIfPresent([NenTrade].self, forKey: .open) ?? []
    }
}

/// Everything the results panel shows about one backtest or strategy.
public struct NenResultsState: Codable, Equatable, Sendable {
    /// Why the run failed, or `null`.
    public let error: String?
    /// Monte Carlo results, or `null`.
    public let monteCarlo: NenMonteCarloState?
    /// Progress while running, or `null`.
    public let progress: NenProgress?
    /// The report, or `null` before one exists.
    public let report: NenResultsReport?
    /// Where the run stands.
    public let status: NenRunStatus2
    /// Sweep rows, or `null` without a sweep.
    public let sweep: [NenSweepRow]?
    /// How the sweep searched, or `null`.
    public let sweepSearch: NenSweepSearch?
    /// Multi-symbol sweep results, or `null`.
    public let sweepSymbols: NenSweepSymbols?
    /// Sweep windows, or `null`.
    public let sweepWindows: [NenSweepWindow]?
    /// Walk-forward result, or `null`.
    public let walkForward: NenWalkForwardSummary?

    public init(error: String? = nil, monteCarlo: NenMonteCarloState? = nil, progress: NenProgress? = nil, report: NenResultsReport? = nil, status: NenRunStatus2 = .idle, sweep: [NenSweepRow]? = nil, sweepSearch: NenSweepSearch? = nil, sweepSymbols: NenSweepSymbols? = nil, sweepWindows: [NenSweepWindow]? = nil, walkForward: NenWalkForwardSummary? = nil) {
        self.error = error
        self.monteCarlo = monteCarlo
        self.progress = progress
        self.report = report
        self.status = status
        self.sweep = sweep
        self.sweepSearch = sweepSearch
        self.sweepSymbols = sweepSymbols
        self.sweepWindows = sweepWindows
        self.walkForward = walkForward
    }

    private enum CodingKeys: String, CodingKey {
        case error
        case monteCarlo
        case progress
        case report
        case status
        case sweep
        case sweepSearch
        case sweepSymbols
        case sweepWindows
        case walkForward
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.error = try c.decodeIfPresent(String.self, forKey: .error)
        self.monteCarlo = try c.decodeIfPresent(NenMonteCarloState.self, forKey: .monteCarlo)
        self.progress = try c.decodeIfPresent(NenProgress.self, forKey: .progress)
        self.report = try c.decodeIfPresent(NenResultsReport.self, forKey: .report)
        self.status = try c.decodeIfPresent(NenRunStatus2.self, forKey: .status) ?? .idle
        self.sweep = try c.decodeIfPresent([NenSweepRow].self, forKey: .sweep)
        self.sweepSearch = try c.decodeIfPresent(NenSweepSearch.self, forKey: .sweepSearch)
        self.sweepSymbols = try c.decodeIfPresent(NenSweepSymbols.self, forKey: .sweepSymbols)
        self.sweepWindows = try c.decodeIfPresent([NenSweepWindow].self, forKey: .sweepWindows)
        self.walkForward = try c.decodeIfPresent(NenWalkForwardSummary.self, forKey: .walkForward)
    }
}

/// A tab the panel can show on its own.
public enum NenResultsTabId: String, Codable, Equatable, Sendable, CaseIterable {
    /// Metric tiles of the report.
    case overview
    /// Long and short metrics side by side.
    case longShort
    /// Closed trades, newest first.
    case trades
    /// Runs kept on the chart.
    case runs
    /// Sweep results with a heatmap.
    case sweep
    /// Walk-forward windows.
    case walkForward
    /// Monte Carlo simulation.
    case monteCarlo
}

/// One tab of the panel.
public struct NenResultsTabModel: Codable, Equatable, Sendable {
    /// Whether the host adds the tab and draws its content.
    public let host: Bool
    /// Unique tab id; selecting it sends this id.
    public let id: String
    /// Text of the tab.
    public let label: String

    public init(host: Bool, id: String, label: String) {
        self.host = host
        self.id = id
        self.label = label
    }
}

/// Who started a run.
public enum NenRunOrigin: String, Codable, Equatable, Sendable, CaseIterable {
    /// The strategy tester.
    case tester
    /// A remote caller.
    case remote
}

/// Where a backtest or sweep started from the tester stands.
public enum NenRunStatus: String, Codable, Equatable, Sendable, CaseIterable {
    /// Nothing has run yet.
    case idle
    /// The run is in flight.
    case running
    /// The run produced its report.
    case done
    /// The run failed.
    case error
    /// The user cancelled the run.
    case cancelled
}

/// Where a backtest or sweep run stands.
public enum NenRunStatus2: String, Codable, Equatable, Sendable, CaseIterable {
    /// No run started.
    case idle
    /// A run is in progress.
    case running
    /// The run finished.
    case done
    /// The run failed.
    case error
    /// The run was cancelled.
    case cancelled
}

/// A user-written Pine script saved under a generated name.
public struct NenScript: Codable, Equatable, Sendable {
    /// Catalogue name of the script, generated when it is first saved.
    public let name: String
    /// Pine source code of the script.
    public let source: String

    public init(name: String, source: String) {
        self.name = name
        self.source = source
    }
}

/// What the script editor shows.
public struct NenScriptEditorModel: Codable, Equatable, Sendable {
    /// Whether a save or removal is running, during which saving, removing and closing are ignored.
    public let busy: Bool
    /// Errors the last Pine check found in the text; cleared when the text changes.
    public let errors: [NenScriptError]
    /// Whether the script is already saved, which lets the editor offer removing it.
    public let isSaved: Bool
    /// Kind of script being edited, or `null` while closed.
    public let kind: NenScriptKind?
    /// The first check error as `line:col message`, the wrong-kind text, or why saving failed; `null` when there is none.
    public let message: String?
    /// Whether the editor is open.
    public let open: Bool
    /// Text of the script.
    public let source: String

    public init(busy: Bool, errors: [NenScriptError], isSaved: Bool, kind: NenScriptKind? = nil, message: String? = nil, open: Bool, source: String) {
        self.busy = busy
        self.errors = errors
        self.isSaved = isSaved
        self.kind = kind
        self.message = message
        self.open = open
        self.source = source
    }

    private enum CodingKeys: String, CodingKey {
        case busy
        case errors
        case isSaved = "is_saved"
        case kind
        case message
        case open
        case source
    }
}

/// One error the Pine check found in a script.
public struct NenScriptError: Codable, Equatable, Sendable {
    /// Error code of the Pine check.
    public let code: String
    /// Column of the error, from 1.
    public let col: Int
    /// Line of the error, from 1.
    public let line: Int
    /// What is wrong.
    public let message: String

    public init(code: String, col: Int, line: Int, message: String) {
        self.code = code
        self.col = col
        self.line = line
        self.message = message
    }
}

/// Which kind of script a custom script is.
public enum NenScriptKind: String, Codable, Equatable, Sendable, CaseIterable {
    /// A Pine `strategy()` script.
    case strategy
    /// A Pine `indicator()` script.
    case indicator
}

/// One swept input.
public struct NenSearchAxis: Codable, Equatable, Sendable {
    /// First value.
    public let from: Double
    /// Input name.
    public let input: String
    /// Increment between values.
    public let step: Double
    /// Last value.
    public let to: Double

    public init(from: Double, input: String, step: Double, to: Double) {
        self.from = from
        self.input = input
        self.step = step
        self.to = to
    }
}

/// A row of choices shown side by side.
public struct NenSelectorModel: Codable, Equatable, Sendable {
    /// Unique selector id; the symbol selector is `backtest-symbol` and the window selector `backtest-window`.
    public let id: String
    /// Text of each choice.
    public let labels: [String]
    /// Index of the picked choice.
    public let selected: Int
    /// Title of the selector.
    public let title: String

    public init(id: String, labels: [String], selected: Int, title: String) {
        self.id = id
        self.labels = labels
        self.selected = selected
        self.title = title
    }
}

/// A batch of backtest trades to show on the chart for one strategy run.
public struct NenSetBacktestTradesArgs: Codable, Equatable, Sendable {
    /// Closed trades of this batch. Left empty when the trades arrive packed in the bytes.
    public let closed: [NenTrade]
    /// Number of closed trades in the packed bytes; the open trades follow them.
    public let closedCount: Int
    /// Index in the run's closed trades where this batch's closed trades start.
    public let closedFrom: Int
    /// Column names of the packed trades in the bytes; must equal the packed trade columns. Omit when trades are sent as objects.
    public let columns: [String]?
    /// Id of the run the trades belong to.
    public let id: String
    /// Open trades of this batch. Left empty when the trades arrive packed in the bytes.
    public let open: [NenTrade]
    /// Number of open trades in the packed bytes.
    public let openCount: Int
    /// Replace the run's trades with this batch instead of appending to them.
    public let reset: Bool
    /// Strings that packed trades refer to by index, such as entry and exit ids and comments.
    public let strings: [String]
    /// Title of the run shown on the chart.
    public let title: String?

    public init(closed: [NenTrade] = [], closedCount: Int = 0, closedFrom: Int, columns: [String]? = nil, id: String, open: [NenTrade] = [], openCount: Int = 0, reset: Bool, strings: [String] = [], title: String? = nil) {
        self.closed = closed
        self.closedCount = closedCount
        self.closedFrom = closedFrom
        self.columns = columns
        self.id = id
        self.open = open
        self.openCount = openCount
        self.reset = reset
        self.strings = strings
        self.title = title
    }

    private enum CodingKeys: String, CodingKey {
        case closed
        case closedCount
        case closedFrom
        case columns
        case id
        case open
        case openCount
        case reset
        case strings
        case title
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.closed = try c.decodeIfPresent([NenTrade].self, forKey: .closed) ?? []
        self.closedCount = try c.decodeIfPresent(Int.self, forKey: .closedCount) ?? 0
        self.closedFrom = try c.decode(Int.self, forKey: .closedFrom)
        self.columns = try c.decodeIfPresent([String].self, forKey: .columns)
        self.id = try c.decode(String.self, forKey: .id)
        self.open = try c.decodeIfPresent([NenTrade].self, forKey: .open) ?? []
        self.openCount = try c.decodeIfPresent(Int.self, forKey: .openCount) ?? 0
        self.reset = try c.decode(Bool.self, forKey: .reset)
        self.strings = try c.decodeIfPresent([String].self, forKey: .strings) ?? []
        self.title = try c.decodeIfPresent(String.self, forKey: .title)
    }
}

/// Which way a column is sorted.
public enum NenSortDirection: String, Codable, Equatable, Sendable, CaseIterable {
    /// Smallest first.
    case asc
    /// Largest first.
    case desc
}

/// The column a table is sorted by.
public struct NenSortState: Codable, Equatable, Sendable {
    /// Id of the sorted column.
    public let columnId: String
    /// Direction of the sort.
    public let direction: NenSortDirection

    public init(columnId: String, direction: NenSortDirection) {
        self.columnId = columnId
        self.direction = direction
    }
}

/// One metric with its long and short values.
public struct NenSplitItem: Codable, Equatable, Sendable {
    /// Metric key, such as `netprofit`.
    public let key: String
    /// Display label.
    public let label: String
    /// Formatted value over long trades.
    public let long: String
    /// Tone of the long value for a signed metric; unset otherwise.
    public let longTone: NenCellTone?
    /// Formatted value over short trades.
    public let short: String
    /// Tone of the short value for a signed metric; unset otherwise.
    public let shortTone: NenCellTone?

    public init(key: String, label: String, long: String, longTone: NenCellTone? = nil, short: String, shortTone: NenCellTone? = nil) {
        self.key = key
        self.label = label
        self.long = long
        self.longTone = longTone
        self.short = short
        self.shortTone = shortTone
    }
}

/// How the two children of a split sit.
public enum NenSplitOrientation: String, Codable, Equatable, Sendable, CaseIterable {
    /// The first child is left of the second.
    case horizontal
    /// The first child is above the second.
    case vertical
}

/// Which side of a cell a new cell takes when the cell is split.
public enum NenSplitSide: String, Codable, Equatable, Sendable, CaseIterable {
    /// The new cell sits left of the split cell.
    case left
    /// The new cell sits right of the split cell.
    case right
    /// The new cell sits above the split cell.
    case top
    /// The new cell sits below the split cell.
    case bottom
}

/// One strategy indicator whose report the panel tracks.
public struct NenStrategyReportEntry: Codable, Equatable, Sendable {
    /// Indicator instance id.
    public let id: String
    /// Whether the panel shows this report.
    public let isShown: Bool
    /// Strategy name.
    public let name: String
    /// `running` until metrics arrive, then `done`.
    public let status: NenRunStatus2

    public init(id: String, isShown: Bool, name: String, status: NenRunStatus2) {
        self.id = id
        self.isShown = isShown
        self.name = name
        self.status = status
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case isShown = "is_shown"
        case name
        case status
    }
}

/// Arguments of the built-in strategy source lookup.
public struct NenStrategySourceArgs: Codable, Equatable, Sendable {
    /// Name of a built-in strategy in the indicator catalogue.
    public let name: String

    public init(name: String) {
        self.name = name
    }
}

/// Arguments of the built-in strategy sweep lookup.
public struct NenStrategySweepArgs: Codable, Equatable, Sendable {
    /// Name of a built-in strategy in the indicator catalogue.
    public let name: String

    public init(name: String) {
        self.name = name
    }
}

/// What the strategy tester shows.
public struct NenStrategyTesterModel: Codable, Equatable, Sendable {
    /// Settings, run, sweep and cancel buttons; a press sends the button id as the `press` action.
    public let buttons: [NenButtonModel]
    /// Hint shown while no strategy is on the chart, or `null`.
    public let hint: String?
    /// Whether the status line reports an error.
    public let isError: Bool
    /// Whether the toolbar lists the Layout button, or `null` while the host has not said the chart is a layout cell.
    public let isLayoutButtonShown: Bool?
    /// Whether the sheet shows its Strategies button, which opens the Strategies tab of the series, indicators and strategies dialog; false without the Trading licence.
    public let isStrategiesButtonShown: Bool
    /// Whether the toolbar lists the Trading entries (the Strategies button and the Custom section of the Indicators list); default true.
    public let listsToolbarEntries: Bool
    /// Whether the tester sheet shows.
    public let open: Bool
    /// Status of the latest run started here.
    public let runStatus: NenRunStatus
    /// Rows of the controls: days and live, the backtest settings while open, and the sweep controls.
    public let sections: [NenSection]
    /// Whether the results panel shows the strategy's own report instead of a backtest.
    public let showsReport: Bool
    /// Line under the buttons for a failed or cancelled run, or `null`.
    public let statusLine: String?
    /// Title of the sheet.
    public let title: String

    public init(buttons: [NenButtonModel], hint: String? = nil, isError: Bool, isLayoutButtonShown: Bool? = nil, isStrategiesButtonShown: Bool, listsToolbarEntries: Bool, open: Bool, runStatus: NenRunStatus, sections: [NenSection], showsReport: Bool, statusLine: String? = nil, title: String) {
        self.buttons = buttons
        self.hint = hint
        self.isError = isError
        self.isLayoutButtonShown = isLayoutButtonShown
        self.isStrategiesButtonShown = isStrategiesButtonShown
        self.listsToolbarEntries = listsToolbarEntries
        self.open = open
        self.runStatus = runStatus
        self.sections = sections
        self.showsReport = showsReport
        self.statusLine = statusLine
        self.title = title
    }
}

/// Values to try for one strategy input in a sweep: `from` to `to` inclusive in steps of `step`.
public struct NenSweepAxis: Codable, Equatable, Sendable {
    /// First value.
    public let from: Double
    /// Increment between values; greater than 0.
    public let step: Double
    /// Last value; included when reached by whole steps.
    public let to: Double

    public init(from: Double, step: Double, to: Double) {
        self.from = from
        self.step = step
        self.to = to
    }
}

/// One result row of a sweep: one input combination.
public struct NenSweepRow: Codable, Equatable, Sendable {
    /// Metrics over the in-sample range.
    public let inSample: [String: NenJSON]
    /// Position of the row in the sweep's run order.
    public let index: Int
    /// The input values of the combination.
    public let inputs: NenInputs
    /// Metrics over the out-of-sample range, or `null` without one.
    public let outOfSample: [String: NenJSON]?
    /// Rank of the combination, or `null` when it was not ranked.
    public let rank: Int?
    /// Ticker the row ran on, or `null` for a single-symbol sweep.
    public let symbol: String?
    /// Index of the walk-forward window the row belongs to.
    public let windowIndex: Int

    public init(inSample: [String: NenJSON], index: Int, inputs: NenInputs, outOfSample: [String: NenJSON]? = nil, rank: Int? = nil, symbol: String? = nil, windowIndex: Int) {
        self.inSample = inSample
        self.index = index
        self.inputs = inputs
        self.outOfSample = outOfSample
        self.rank = rank
        self.symbol = symbol
        self.windowIndex = windowIndex
    }
}

/// How a sweep searched.
public struct NenSweepSearch: Codable, Equatable, Sendable {
    /// The swept inputs.
    public let axes: [NenSearchAxis]
    /// The values of each axis, in axis order.
    public let axisValues: [[Double]]
    /// Number of combinations in the full grid.
    public let gridSize: Int
    /// The search mode.
    public let search: NenSweepSearchMode
    /// Number of combinations tried.
    public let tried: Int

    public init(axes: [NenSearchAxis], axisValues: [[Double]], gridSize: Int, search: NenSweepSearchMode, tried: Int) {
        self.axes = axes
        self.axisValues = axisValues
        self.gridSize = gridSize
        self.search = search
        self.tried = tried
    }
}

/// How a sweep picks the combinations it tries.
public enum NenSweepSearchMode: String, Codable, Equatable, Sendable, CaseIterable {
    /// Every combination.
    case grid
    /// Random combinations.
    case random
    /// A genetic search.
    case genetic
}

/// A symbol a sweep could not run on.
public struct NenSweepSymbolFailure: Codable, Equatable, Sendable {
    /// Why it failed.
    public let message: String
    /// Ticker that failed.
    public let symbol: String

    public init(message: String, symbol: String) {
        self.message = message
        self.symbol = symbol
    }
}

/// What a multi-symbol sweep adds to its rows.
public struct NenSweepSymbols: Codable, Equatable, Sendable {
    /// Rows summed over symbols.
    public let aggregate: [NenAggregateRow]
    /// Symbols the sweep failed on.
    public let failed: [NenSweepSymbolFailure]
    /// Warnings the sweep raised.
    public let warnings: [String]

    public init(aggregate: [NenAggregateRow] = [], failed: [NenSweepSymbolFailure] = [], warnings: [String] = []) {
        self.aggregate = aggregate
        self.failed = failed
        self.warnings = warnings
    }

    private enum CodingKeys: String, CodingKey {
        case aggregate
        case failed
        case warnings
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.aggregate = try c.decodeIfPresent([NenAggregateRow].self, forKey: .aggregate) ?? []
        self.failed = try c.decodeIfPresent([NenSweepSymbolFailure].self, forKey: .failed) ?? []
        self.warnings = try c.decodeIfPresent([String].self, forKey: .warnings) ?? []
    }
}

/// One in-sample and out-of-sample range pair of a sweep.
public struct NenSweepWindow: Codable, Equatable, Sendable {
    /// Start of the in-sample range in milliseconds since the Unix epoch.
    public let inSampleFrom: Double
    /// End of the in-sample range in milliseconds since the Unix epoch.
    public let inSampleTo: Double
    /// Start of the out-of-sample range, or `null` without one.
    public let outOfSampleFrom: Double?
    /// End of the out-of-sample range, or `null` without one.
    public let outOfSampleTo: Double?

    public init(inSampleFrom: Double, inSampleTo: Double, outOfSampleFrom: Double? = nil, outOfSampleTo: Double? = nil) {
        self.inSampleFrom = inSampleFrom
        self.inSampleTo = inSampleTo
        self.outOfSampleFrom = outOfSampleFrom
        self.outOfSampleTo = outOfSampleTo
    }
}

/// One synced kind of change.
public enum NenSyncLinkName: String, Codable, Equatable, Sendable, CaseIterable {
    /// Crosshair moves together.
    case crosshair
    /// Scroll and zoom move together.
    case timeAndZoom
    /// Symbol changes together.
    case symbol
    /// Interval changes together.
    case interval
    /// Drawings are shared between cells on the same symbol.
    case drawings
}

/// The five sync links, each a toggle.
public struct NenSyncLinks: Codable, Equatable, Sendable {
    /// Crosshair moves together.
    public let crosshair: Bool
    /// Drawings are shared between cells on the same symbol.
    public let drawings: Bool
    /// Interval changes together.
    public let interval: Bool
    /// Symbol changes together.
    public let symbol: Bool
    /// Scroll and zoom move together.
    public let timeAndZoom: Bool

    public init(crosshair: Bool = true, drawings: Bool = true, interval: Bool = false, symbol: Bool = false, timeAndZoom: Bool = true) {
        self.crosshair = crosshair
        self.drawings = drawings
        self.interval = interval
        self.symbol = symbol
        self.timeAndZoom = timeAndZoom
    }

    private enum CodingKeys: String, CodingKey {
        case crosshair
        case drawings
        case interval
        case symbol
        case timeAndZoom
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.crosshair = try c.decodeIfPresent(Bool.self, forKey: .crosshair) ?? true
        self.drawings = try c.decodeIfPresent(Bool.self, forKey: .drawings) ?? true
        self.interval = try c.decodeIfPresent(Bool.self, forKey: .interval) ?? false
        self.symbol = try c.decodeIfPresent(Bool.self, forKey: .symbol) ?? false
        self.timeAndZoom = try c.decodeIfPresent(Bool.self, forKey: .timeAndZoom) ?? true
    }
}

/// One configured tab: a built-in tab id, or a tab the host adds.
public enum NenTabConfig: Codable, Equatable, Sendable {
    /// A built-in tab.
    case resultsTabId(NenResultsTabId)
    /// A tab the host adds.
    case hostTab(NenHostTab)

    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let value = try? c.decode(NenResultsTabId.self) {
            self = .resultsTabId(value)
            return
        }
        if let value = try? c.decode(NenHostTab.self) {
            self = .hostTab(value)
            return
        }
        throw DecodingError.typeMismatch(NenTabConfig.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "no variant matches"))
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .resultsTabId(let value):
            try c.encode(value)
        case .hostTab(let value):
            try c.encode(value)
        }
    }
}

/// One cell of a data table.
public struct NenTableCell: Codable, Equatable, Sendable {
    /// Formatted text.
    public let text: String
    /// `up` or `down` for a signed value; unset otherwise.
    public let tone: NenCellTone?

    public init(text: String, tone: NenCellTone? = nil) {
        self.text = text
        self.tone = tone
    }
}

/// One column of a data table.
public struct NenTableColumn: Codable, Equatable, Sendable {
    /// Unique column id; sorting by it sends this id.
    public let id: String
    /// Whether the column holds numbers, which are drawn right-aligned.
    public let isNumeric: Bool
    /// Text of the header.
    public let label: String

    public init(id: String, isNumeric: Bool, label: String) {
        self.id = id
        self.isNumeric = isNumeric
        self.label = label
    }
}

/// One row of a data table.
public struct NenTableRow: Codable, Equatable, Sendable {
    /// Cells in column order.
    public let cells: [NenTableCell]
    /// Whether the row is drawn dimmed because it was not ranked or has no result.
    public let isMuted: Bool
    /// Unique row key; pressing the row sends this key.
    public let key: String

    public init(cells: [NenTableCell], isMuted: Bool, key: String) {
        self.cells = cells
        self.isMuted = isMuted
        self.key = key
    }
}

/// One strategy trade, open or closed.
public struct NenTrade: Codable, Equatable, Sendable {
    /// Total commission paid on the trade, entry plus exit.
    public let commission: Double
    /// Index of the bar the trade opened on.
    public let entryBarIndex: Int
    /// Comment of the entry order.
    public let entryComment: String
    /// Commission paid on the entry. Default 0.
    public let entryCommission: Double
    /// Id of the entry order that opened the trade.
    public let entryId: String
    /// Fill price of the entry.
    public let entryPrice: Double
    /// Time of the entry bar in milliseconds since the Unix epoch.
    public let entryTime: Int
    /// Index of the bar the trade closed on; absent while the trade is open.
    public let exitBarIndex: Int?
    /// Comment of the exit order; absent while the trade is open.
    public let exitComment: String?
    /// Id of the order that closed the trade; absent while the trade is open.
    public let exitId: String?
    /// Fill price of the exit; absent while the trade is open.
    public let exitPrice: Double?
    /// Time of the exit bar in milliseconds since the Unix epoch; absent while the trade is open.
    public let exitTime: Int?
    /// Funding charged while the trade was open, subtracted from profit. Default 0.
    public let funding: Double
    /// Largest loss the trade reached, as a positive amount in account currency.
    public let maxDrawdown: Double
    /// Largest profit the trade reached, in account currency.
    public let maxRunup: Double
    /// Profit in account currency after commission and funding. An open trade is marked at the latest price.
    public let profit: Double
    /// Profit as a percentage of the entry value (entry price times size times point value).
    public let profitPercent: Double
    /// Signed quantity: positive for a long trade, negative for a short one.
    public let size: Double

    public init(commission: Double, entryBarIndex: Int, entryComment: String, entryCommission: Double = 0, entryId: String, entryPrice: Double, entryTime: Int, exitBarIndex: Int? = nil, exitComment: String? = nil, exitId: String? = nil, exitPrice: Double? = nil, exitTime: Int? = nil, funding: Double = 0, maxDrawdown: Double, maxRunup: Double, profit: Double, profitPercent: Double, size: Double) {
        self.commission = commission
        self.entryBarIndex = entryBarIndex
        self.entryComment = entryComment
        self.entryCommission = entryCommission
        self.entryId = entryId
        self.entryPrice = entryPrice
        self.entryTime = entryTime
        self.exitBarIndex = exitBarIndex
        self.exitComment = exitComment
        self.exitId = exitId
        self.exitPrice = exitPrice
        self.exitTime = exitTime
        self.funding = funding
        self.maxDrawdown = maxDrawdown
        self.maxRunup = maxRunup
        self.profit = profit
        self.profitPercent = profitPercent
        self.size = size
    }

    private enum CodingKeys: String, CodingKey {
        case commission
        case entryBarIndex
        case entryComment
        case entryCommission
        case entryId
        case entryPrice
        case entryTime
        case exitBarIndex
        case exitComment
        case exitId
        case exitPrice
        case exitTime
        case funding
        case maxDrawdown
        case maxRunup
        case profit
        case profitPercent
        case size
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.commission = try c.decode(Double.self, forKey: .commission)
        self.entryBarIndex = try c.decode(Int.self, forKey: .entryBarIndex)
        self.entryComment = try c.decode(String.self, forKey: .entryComment)
        self.entryCommission = try c.decodeIfPresent(Double.self, forKey: .entryCommission) ?? 0
        self.entryId = try c.decode(String.self, forKey: .entryId)
        self.entryPrice = try c.decode(Double.self, forKey: .entryPrice)
        self.entryTime = try c.decode(Int.self, forKey: .entryTime)
        self.exitBarIndex = try c.decodeIfPresent(Int.self, forKey: .exitBarIndex)
        self.exitComment = try c.decodeIfPresent(String.self, forKey: .exitComment)
        self.exitId = try c.decodeIfPresent(String.self, forKey: .exitId)
        self.exitPrice = try c.decodeIfPresent(Double.self, forKey: .exitPrice)
        self.exitTime = try c.decodeIfPresent(Int.self, forKey: .exitTime)
        self.funding = try c.decodeIfPresent(Double.self, forKey: .funding) ?? 0
        self.maxDrawdown = try c.decode(Double.self, forKey: .maxDrawdown)
        self.maxRunup = try c.decode(Double.self, forKey: .maxRunup)
        self.profit = try c.decode(Double.self, forKey: .profit)
        self.profitPercent = try c.decode(Double.self, forKey: .profitPercent)
        self.size = try c.decode(Double.self, forKey: .size)
    }
}

/// A change to the trades of one strategy indicator.
public struct NenTradesDelta: Codable, Equatable, Sendable {
    /// Closed trades from `closed_from` on.
    public let closed: [NenTrade]
    /// Index in the closed trades where `closed` starts.
    public let closedFrom: Int
    /// Indicator instance id.
    public let id: String
    /// Strategy name.
    public let name: String
    /// All trades still open.
    public let open: [NenTrade]
    /// Whether `closed` replaces all closed trades.
    public let reset: Bool

    public init(closed: [NenTrade], closedFrom: Int, id: String, name: String, open: [NenTrade], reset: Bool) {
        self.closed = closed
        self.closedFrom = closedFrom
        self.id = id
        self.name = name
        self.open = open
        self.reset = reset
    }
}

/// Pane side the labels and buttons of the order and position lines sit on.
public enum NenTradingAlign: String, Codable, Equatable, Sendable, CaseIterable {
    /// Labels and buttons on the left; with extendLines off the lines run from the left edge to the last bar.
    case left
    /// Labels and buttons on the right; with extendLines off the lines run from the last bar to the right edge.
    case right
}

/// Arguments of the Trading tier check.
public struct NenTradingFeatureArgs: Codable, Equatable, Sendable {
    /// Name of the feature that needs the Trading tier, quoted in the message shown when the tier is missing.
    public let feature: String

    public init(feature: String) {
        self.feature = feature
    }
}

/// Name of a trading overlay template that Trading-tier hosts register. Each name is also the overlay name on the wire.
public enum NenTradingOverlay: String, Codable, Equatable, Sendable, CaseIterable {
    /// The open position: a price line with its size, PnL and reverse button.
    case positionLine
    /// The price at which the open position makes no profit or loss.
    case breakEvenPriceLine
    /// The price at which the exchange liquidates the open position.
    case liquidationPriceLine
    /// The open orders resting on the book, one price line each.
    case openOrderLine
    /// The filled buy and sell orders, drawn as markers on their bars.
    case orderHistoryLine
    /// An order awaiting confirmation, with confirm and reject buttons.
    case pendingOrderLine
    /// The take-profit price line attached to a position or order.
    case takeProfitLine
    /// The stop-loss price line attached to a position or order.
    case stopLossLine
    /// A price alert line.
    case alertLine
}

/// Trading display and behaviour settings, at `chart.trading` in the chart settings.
public struct NenTradingSettings: Codable, Equatable, Sendable {
    /// Pane side the labels and buttons of the order and position lines sit on; with extendLines off the lines run between it and the last bar. Default left.
    public let align: NenTradingAlign
    /// Show the take profit and stop loss lines; needs positions. Default true.
    public let brackets: Bool
    /// Show a text label on each execution mark. Default false.
    public let executionLabels: Bool
    /// Show the order history marks. Default true.
    public let executions: Bool
    /// Extend the order and position lines across the whole pane; when false they stop at the last bar. Default true.
    public let extendLines: Bool
    /// Keep the trading overlays visible in snapshots; when false they are hidden while a snapshot is captured. Default false.
    public let inSnapshot: Bool
    /// Host preference for placing orders with one click. The core never acts on it. Default false.
    public let oneClick: Bool
    /// Unit of the profit and loss value on the position line. Default money.
    public let pnl: NenPnlMode
    /// Show the position, break-even, liquidation and open order lines. Default true.
    public let positions: Bool
    /// Host preference for notifying only about rejected orders. The core never acts on it. Default false.
    public let rejectionsOnly: Bool
    /// Show the reverse button on the position line. Default true.
    public let reverse: Bool
    /// Host preference for playing a sound on execution. The core never acts on it. Default false.
    public let sound: Bool

    public init(align: NenTradingAlign = .left, brackets: Bool = true, executionLabels: Bool = false, executions: Bool = true, extendLines: Bool = true, inSnapshot: Bool = false, oneClick: Bool = false, pnl: NenPnlMode = .money, positions: Bool = true, rejectionsOnly: Bool = false, reverse: Bool = true, sound: Bool = false) {
        self.align = align
        self.brackets = brackets
        self.executionLabels = executionLabels
        self.executions = executions
        self.extendLines = extendLines
        self.inSnapshot = inSnapshot
        self.oneClick = oneClick
        self.pnl = pnl
        self.positions = positions
        self.rejectionsOnly = rejectionsOnly
        self.reverse = reverse
        self.sound = sound
    }

    private enum CodingKeys: String, CodingKey {
        case align
        case brackets
        case executionLabels
        case executions
        case extendLines
        case inSnapshot
        case oneClick
        case pnl
        case positions
        case rejectionsOnly
        case reverse
        case sound
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.align = try c.decodeIfPresent(NenTradingAlign.self, forKey: .align) ?? .left
        self.brackets = try c.decodeIfPresent(Bool.self, forKey: .brackets) ?? true
        self.executionLabels = try c.decodeIfPresent(Bool.self, forKey: .executionLabels) ?? false
        self.executions = try c.decodeIfPresent(Bool.self, forKey: .executions) ?? true
        self.extendLines = try c.decodeIfPresent(Bool.self, forKey: .extendLines) ?? true
        self.inSnapshot = try c.decodeIfPresent(Bool.self, forKey: .inSnapshot) ?? false
        self.oneClick = try c.decodeIfPresent(Bool.self, forKey: .oneClick) ?? false
        self.pnl = try c.decodeIfPresent(NenPnlMode.self, forKey: .pnl) ?? .money
        self.positions = try c.decodeIfPresent(Bool.self, forKey: .positions) ?? true
        self.rejectionsOnly = try c.decodeIfPresent(Bool.self, forKey: .rejectionsOnly) ?? false
        self.reverse = try c.decodeIfPresent(Bool.self, forKey: .reverse) ?? true
        self.sound = try c.decodeIfPresent(Bool.self, forKey: .sound) ?? false
    }
}

/// The result of a walk-forward run.
public struct NenWalkForwardSummary: Codable, Equatable, Sendable {
    /// Out-of-sample over in-sample performance, or `null` when it is undefined.
    public let efficiency: Double?
    /// The report of the stitched out-of-sample trading.
    public let report: NenResultsReport
    /// One entry per window.
    public let windows: [NenWalkForwardWindow]

    public init(efficiency: Double? = nil, report: NenResultsReport, windows: [NenWalkForwardWindow]) {
        self.efficiency = efficiency
        self.report = report
        self.windows = windows
    }
}

/// One window of a walk-forward run.
public struct NenWalkForwardWindow: Codable, Equatable, Sendable {
    /// In-sample score of the picked inputs.
    public let inSampleScore: Double?
    /// Inputs picked in-sample, or `null` when no run was eligible.
    public let inputs: NenInputs?
    /// Out-of-sample score of the picked inputs.
    public let outOfSampleScore: Double?
    /// The window's ranges.
    public let window: NenSweepWindow

    public init(inSampleScore: Double? = nil, inputs: NenInputs? = nil, outOfSampleScore: Double? = nil, window: NenSweepWindow) {
        self.inSampleScore = inSampleScore
        self.inputs = inputs
        self.outOfSampleScore = outOfSampleScore
        self.window = window
    }
}

/// An action a host sends to the layout store.
public enum NenLayoutAction: Encodable, Equatable, Sendable {
    /// Sets host facts the layout cannot know; a left-out field keeps its value.
    case configure(animationSettleTime: Double? = nil, defaultTicker: String? = nil, reduceMotion: Bool? = nil)
    /// Reports the width of the layout view in pixels; a view narrower than a phone's maximum width shows one cell.
    case setViewWidth(height: Double, width: Double)
    /// Moves the sliding cells toward their places to the host's frame time; the first tick after a change only records the time.
    case tick(nowMs: Double)
    /// Opens or closes the layout picker menu.
    case setMenuOpen(anchor: NenAnchorRect? = nil, open: Bool)
    /// Chooses an item of the layout picker menu by its id.
    case choose(id: String)
    /// Replaces the layout with the stored value the host loaded: a layout document, a plain settings document from before layouts, or anything else for a new layout.
    case loadLayout(document: NenJSON)
    /// Reports whether the host's chart of a cell is ready for the chrome to act on; `false` once the host releases that chart.
    case setCellReady(cellId: String, ready: Bool)
    /// Makes a cell the active one.
    case activateCell(cellId: String)
    /// Splits a cell and puts a new cell on one side of it; refused while the tier does not grant several cells or at 16 cells.
    case splitCell(cellId: String, side: NenSplitSide)
    /// Closes a cell, whose sibling takes its space; the last cell cannot be closed.
    case closeCell(cellId: String)
    /// Moves a divider, keeping its ratio between 0.1 and 0.9.
    case moveDivider(path: [NenDividerStep], ratio: Double)
    /// Replaces the layout by an equal grid of 1, 2, 4, 9 or 16 cells, keeping the first existing cells; more than one cell is refused while the tier does not grant several.
    case applyPreset(count: Int)
    /// Turns a sync link on or off.
    case setSyncLink(name: NenSyncLinkName, on: Bool)
    /// Records what a cell's chart reports; a field left out keeps its value.
    case updateCell(cellId: String, feed: String? = nil, period: NenJSON? = nil, settings: NenJSON? = nil, symbol: NenJSON? = nil)

    /// The store these actions go to.
    public static var kind: NenStoreKind { .layout }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case animationSettleTime
        case defaultTicker
        case reduceMotion
        case height
        case width
        case nowMs
        case anchor
        case open
        case id
        case document
        case cellId
        case ready
        case side
        case path
        case ratio
        case count
        case name
        case on
        case feed
        case period
        case settings
        case symbol
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .configure(let animationSettleTime, let defaultTicker, let reduceMotion):
            try c.encode("configure", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(animationSettleTime, forKey: .animationSettleTime)
            try args.encodeIfPresent(defaultTicker, forKey: .defaultTicker)
            try args.encodeIfPresent(reduceMotion, forKey: .reduceMotion)
        case .setViewWidth(let height, let width):
            try c.encode("setViewWidth", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(height, forKey: .height)
            try args.encode(width, forKey: .width)
        case .tick(let nowMs):
            try c.encode("tick", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(nowMs, forKey: .nowMs)
        case .setMenuOpen(let anchor, let open):
            try c.encode("setMenuOpen", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(anchor, forKey: .anchor)
            try args.encode(open, forKey: .open)
        case .choose(let id):
            try c.encode("choose", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .loadLayout(let document):
            try c.encode("loadLayout", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(document, forKey: .document)
        case .setCellReady(let cellId, let ready):
            try c.encode("setCellReady", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(cellId, forKey: .cellId)
            try args.encode(ready, forKey: .ready)
        case .activateCell(let cellId):
            try c.encode("activateCell", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(cellId, forKey: .cellId)
        case .splitCell(let cellId, let side):
            try c.encode("splitCell", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(cellId, forKey: .cellId)
            try args.encode(side, forKey: .side)
        case .closeCell(let cellId):
            try c.encode("closeCell", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(cellId, forKey: .cellId)
        case .moveDivider(let path, let ratio):
            try c.encode("moveDivider", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(path, forKey: .path)
            try args.encode(ratio, forKey: .ratio)
        case .applyPreset(let count):
            try c.encode("applyPreset", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(count, forKey: .count)
        case .setSyncLink(let name, let on):
            try c.encode("setSyncLink", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(name, forKey: .name)
            try args.encode(on, forKey: .on)
        case .updateCell(let cellId, let feed, let period, let settings, let symbol):
            try c.encode("updateCell", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(cellId, forKey: .cellId)
            try args.encodeIfPresent(feed, forKey: .feed)
            try args.encodeIfPresent(period, forKey: .period)
            try args.encodeIfPresent(settings, forKey: .settings)
            try args.encodeIfPresent(symbol, forKey: .symbol)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the strategyTester store.
public enum NenStrategyTesterAction: Encodable, Equatable, Sendable {
    /// Sets whether the tester starts open and whether picking a strategy opens it.
    case configure(openOnStrategyPick: Bool? = nil, toolbarEntries: Bool? = nil, visible: Bool? = nil)
    /// Opens or closes the tester.
    case setOpen(open: Bool)
    /// Reports the timestamps in milliseconds of the first and last bar the chart has loaded; `null` for none.
    case setBars(first: Double? = nil, last: Double? = nil)
    /// Tells the tester the chart is a cell of a layout; `isShown` says whether the licence grants several charts, which lists the toolbar's Layout button.
    case setLayoutButtonShown(isShown: Bool)
    /// Names the chart strategies that have a report of their own.
    case setReportedStrategies(names: [String])
    /// Answers the `strategySweep` event with the sweep axes a strategy suggests; `null` when loading them failed.
    case strategySweep(axes: [String: NenSweepAxis]? = nil, name: String)
    /// Gives the Pine source of a custom strategy.
    case strategySource(name: String, source: String)
    /// Chooses a row, Edit action or footer action of the dialog's Strategies tab by its id.
    case chooseStrategyItem(id: String)
    /// Opens the chart contents dialog on its Strategies tab.
    case openStrategies
    /// Reports that a new custom strategy was saved under `name`.
    case newStrategySaved(name: String)
    /// Changes the control of a row; `null` clears it.
    case setRow(id: String, value: NenControlValue? = nil)
    /// Presses a button by its id.
    case press(id: String)
    /// Shows the backtest run `id` in the tester and opens it.
    case showBacktestRun(id: String)
    /// Reports how far run `id` has got.
    case runProgress(done: Double, id: String, total: Double)
    /// Reports that run `id` produced its report.
    case runFinished(id: String)
    /// Reports that run `id` failed.
    case runFailed(id: String, message: String)
    /// Reports that the worker stopped run `id`.
    case runCancelled(id: String)

    /// The store these actions go to.
    public static var kind: NenStoreKind { .strategyTester }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case openOnStrategyPick
        case toolbarEntries
        case visible
        case open
        case first
        case last
        case isShown
        case names
        case axes
        case name
        case source
        case id
        case value
        case done
        case total
        case message
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .configure(let openOnStrategyPick, let toolbarEntries, let visible):
            try c.encode("configure", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(openOnStrategyPick, forKey: .openOnStrategyPick)
            try args.encodeIfPresent(toolbarEntries, forKey: .toolbarEntries)
            try args.encodeIfPresent(visible, forKey: .visible)
        case .setOpen(let open):
            try c.encode("setOpen", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(open, forKey: .open)
        case .setBars(let first, let last):
            try c.encode("setBars", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(first, forKey: .first)
            try args.encodeIfPresent(last, forKey: .last)
        case .setLayoutButtonShown(let isShown):
            try c.encode("setLayoutButtonShown", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(isShown, forKey: .isShown)
        case .setReportedStrategies(let names):
            try c.encode("setReportedStrategies", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(names, forKey: .names)
        case .strategySweep(let axes, let name):
            try c.encode("strategySweep", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(axes, forKey: .axes)
            try args.encode(name, forKey: .name)
        case .strategySource(let name, let source):
            try c.encode("strategySource", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(name, forKey: .name)
            try args.encode(source, forKey: .source)
        case .chooseStrategyItem(let id):
            try c.encode("chooseStrategyItem", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .openStrategies:
            try c.encode("openStrategies", forKey: .action)
        case .newStrategySaved(let name):
            try c.encode("newStrategySaved", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(name, forKey: .name)
        case .setRow(let id, let value):
            try c.encode("setRow", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
            try args.encodeIfPresent(value, forKey: .value)
        case .press(let id):
            try c.encode("press", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .showBacktestRun(let id):
            try c.encode("showBacktestRun", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .runProgress(let done, let id, let total):
            try c.encode("runProgress", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(done, forKey: .done)
            try args.encode(id, forKey: .id)
            try args.encode(total, forKey: .total)
        case .runFinished(let id):
            try c.encode("runFinished", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .runFailed(let id, let message):
            try c.encode("runFailed", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
            try args.encode(message, forKey: .message)
        case .runCancelled(let id):
            try c.encode("runCancelled", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the resultsPanel store.
public enum NenResultsPanelAction: Encodable, Equatable, Sendable {
    /// Sets how the panel is configured; each field left out keeps its value.
    case configure(heatmapInputs: [String]? = nil, labels: [String: String]? = nil, metrics: [String]? = nil, rankMetric: String? = nil, tabs: [NenTabConfig]? = nil)
    /// Replaces the state the panel shows.
    case setState(state: NenResultsState)
    /// Replaces the runs kept on the chart.
    case setRuns(hasSweep: Bool, runs: [NenChartRun], selectedRunId: String? = nil)
    /// Reports the trades of a strategy indicator; the store then asks for its metrics with a `getStrategyReport` event.
    case strategyTrades
    /// Answers a `getStrategyReport` event.
    case strategyMetrics(id: String, initialCapital: Double? = nil, metrics: [String: NenJSON]? = nil, qtyType: NenQtyType? = nil)
    /// Sets the Monte Carlo of the strategy report whose `runMonteCarlo` event carried a `report`, while the panel shows that report.
    case setReportMonteCarlo(monteCarlo: NenMonteCarloState? = nil)
    /// Stops tracking every strategy indicator that is not in `present`.
    case pruneStrategyReports(present: [String])
    /// Shows the tracked report of a strategy indicator in place of the state set by `setState`.
    case showStrategyReport(id: String? = nil)
    /// Shows a tab.
    case selectTab(id: String)
    /// Sorts the Runs or Sweep table by a column; sorting by the sorted column again flips the direction.
    case sortBy(columnId: String)
    /// Shows a page of the table of the shown tab.
    case setPage(page: Int)
    /// Presses a row of the shown tab's table: on Runs it raises `selectRun`, on Sweep it picks the row for Monte Carlo.
    case selectRow(key: String)
    /// Picks a choice of the Sweep tab's symbol selector.
    case selectSymbol(index: Int)
    /// Picks a choice of the Sweep tab's window selector.
    case selectWindow(index: Int)
    /// Puts a swept input on the heatmap's horizontal axis; the axes swap when it is the vertical one.
    case setHeatmapX(name: String)
    /// Puts a swept input on the heatmap's vertical axis; the axes swap when it is the horizontal one.
    case setHeatmapY(name: String)
    /// Changes a Monte Carlo option row; `null` clears it. A value the field does not accept is rejected.
    case setMonteCarloRow(id: String, value: NenControlValue? = nil)
    /// Runs Monte Carlo for the picked sweep row; raises `runMonteCarlo`.
    case runMonteCarlo
    /// Opens the sweep results from the Runs tab; raises `showSweep`.
    case showSweep

    /// The store these actions go to.
    public static var kind: NenStoreKind { .resultsPanel }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case heatmapInputs
        case labels
        case metrics
        case rankMetric
        case tabs
        case state
        case hasSweep
        case runs
        case selectedRunId
        case id
        case initialCapital
        case qtyType
        case monteCarlo
        case present
        case columnId
        case page
        case key
        case index
        case name
        case value
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .configure(let heatmapInputs, let labels, let metrics, let rankMetric, let tabs):
            try c.encode("configure", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(heatmapInputs, forKey: .heatmapInputs)
            try args.encodeIfPresent(labels, forKey: .labels)
            try args.encodeIfPresent(metrics, forKey: .metrics)
            try args.encodeIfPresent(rankMetric, forKey: .rankMetric)
            try args.encodeIfPresent(tabs, forKey: .tabs)
        case .setState(let state):
            try c.encode("setState", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(state, forKey: .state)
        case .setRuns(let hasSweep, let runs, let selectedRunId):
            try c.encode("setRuns", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(hasSweep, forKey: .hasSweep)
            try args.encode(runs, forKey: .runs)
            try args.encodeIfPresent(selectedRunId, forKey: .selectedRunId)
        case .strategyTrades:
            try c.encode("strategyTrades", forKey: .action)
        case .strategyMetrics(let id, let initialCapital, let metrics, let qtyType):
            try c.encode("strategyMetrics", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
            try args.encodeIfPresent(initialCapital, forKey: .initialCapital)
            try args.encodeIfPresent(metrics, forKey: .metrics)
            try args.encodeIfPresent(qtyType, forKey: .qtyType)
        case .setReportMonteCarlo(let monteCarlo):
            try c.encode("setReportMonteCarlo", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(monteCarlo, forKey: .monteCarlo)
        case .pruneStrategyReports(let present):
            try c.encode("pruneStrategyReports", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(present, forKey: .present)
        case .showStrategyReport(let id):
            try c.encode("showStrategyReport", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(id, forKey: .id)
        case .selectTab(let id):
            try c.encode("selectTab", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .sortBy(let columnId):
            try c.encode("sortBy", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(columnId, forKey: .columnId)
        case .setPage(let page):
            try c.encode("setPage", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(page, forKey: .page)
        case .selectRow(let key):
            try c.encode("selectRow", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(key, forKey: .key)
        case .selectSymbol(let index):
            try c.encode("selectSymbol", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(index, forKey: .index)
        case .selectWindow(let index):
            try c.encode("selectWindow", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(index, forKey: .index)
        case .setHeatmapX(let name):
            try c.encode("setHeatmapX", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(name, forKey: .name)
        case .setHeatmapY(let name):
            try c.encode("setHeatmapY", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(name, forKey: .name)
        case .setMonteCarloRow(let id, let value):
            try c.encode("setMonteCarloRow", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
            try args.encodeIfPresent(value, forKey: .value)
        case .runMonteCarlo:
            try c.encode("runMonteCarlo", forKey: .action)
        case .showSweep:
            try c.encode("showSweep", forKey: .action)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the pineInputs store.
public enum NenPineInputsAction: Encodable, Equatable, Sendable {
    /// Opens the panel for the indicator with this id; the chart's `indicatorTooltipButtonClick` for the `inputs` button does the same. Nothing shows while the indicator's script has no inputs.
    case open(indicatorId: String)
    /// Sets the value of one input row. A colour row takes a CSS colour string, which is stored as a packed number; a value the row cannot hold changes nothing.
    case change(row: String, value: NenJSON)
    /// Writes the values as the indicator's calculation parameters. The panel stays open, so an error the rerun raises shows next to its field.
    case save
    /// Closes the panel and drops values that were not saved.
    case cancel
    /// Opens the script editor on a saved script, or on an empty draft when `name` is `null`. A name that is not in the saved list leaves the editor closed.
    case openScript(kind: NenScriptKind, name: String? = nil)
    /// Replaces the text of the script and clears its errors.
    case editSource(source: String)
    /// Asks the host to check the text without saving it.
    case checkScript
    /// Checks the text, then registers and saves the script under its name, or under a generated name when it is new. On success the editor closes, a saved indicator is added to the chart and a saved strategy replaces the strategy on the chart. Ignored while busy.
    case saveScript
    /// Removes the edited script from the chart, the registry and the saved list, then closes the editor. Ignored for an unsaved script and while busy.
    case removeScript
    /// Closes the editor and drops its text. Ignored while busy.
    case closeScript
    /// Supplies the saved scripts of a kind, as loaded by the host; the store has each one checked and asks the host to register those that pass.
    case loadScripts(kind: NenScriptKind, scripts: [NenScript])
    /// Answers a `checkPine` with the errors found in `source`.
    case pineChecked(errors: [NenScriptError], isStrategy: Bool? = nil, source: String)
    /// Answers `saveScripts`: the list is persisted.
    case scriptsSaved
    /// Answers `saveScripts`: persisting failed.
    case scriptsSaveFailed(message: String)

    /// The store these actions go to.
    public static var kind: NenStoreKind { .pineInputs }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case indicatorId
        case row
        case value
        case kind
        case name
        case source
        case scripts
        case errors
        case isStrategy
        case message
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .open(let indicatorId):
            try c.encode("open", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(indicatorId, forKey: .indicatorId)
        case .change(let row, let value):
            try c.encode("change", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(row, forKey: .row)
            try args.encode(value, forKey: .value)
        case .save:
            try c.encode("save", forKey: .action)
        case .cancel:
            try c.encode("cancel", forKey: .action)
        case .openScript(let kind, let name):
            try c.encode("openScript", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(kind, forKey: .kind)
            try args.encodeIfPresent(name, forKey: .name)
        case .editSource(let source):
            try c.encode("editSource", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(source, forKey: .source)
        case .checkScript:
            try c.encode("checkScript", forKey: .action)
        case .saveScript:
            try c.encode("saveScript", forKey: .action)
        case .removeScript:
            try c.encode("removeScript", forKey: .action)
        case .closeScript:
            try c.encode("closeScript", forKey: .action)
        case .loadScripts(let kind, let scripts):
            try c.encode("loadScripts", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(kind, forKey: .kind)
            try args.encode(scripts, forKey: .scripts)
        case .pineChecked(let errors, let isStrategy, let source):
            try c.encode("pineChecked", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(errors, forKey: .errors)
            try args.encodeIfPresent(isStrategy, forKey: .isStrategy)
            try args.encode(source, forKey: .source)
        case .scriptsSaved:
            try c.encode("scriptsSaved", forKey: .action)
        case .scriptsSaveFailed(let message):
            try c.encode("scriptsSaveFailed", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(message, forKey: .message)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}
