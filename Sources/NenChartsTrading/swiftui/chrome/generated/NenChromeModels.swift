import Foundation
import NenChartsChrome

/// An indicator the indicators menu offers: a name, or a name pinned to a pane.
public enum NenCatalogueEntry: Codable, Equatable, Sendable {
    /// An indicator name.
    case text(String)
    /// An indicator in a given pane.
    case object(NenCatalogueEntryObject)

    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let value = try? c.decode(String.self) {
            self = .text(value)
            return
        }
        if let value = try? c.decode(NenCatalogueEntryObject.self) {
            self = .object(value)
            return
        }
        throw DecodingError.typeMismatch(NenCatalogueEntry.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "no variant matches"))
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .text(let value):
            try c.encode(value)
        case .object(let value):
            try c.encode(value)
        }
    }
}

/// What the series, indicators and strategies dialog shows.
public struct NenChartContentsModel: Codable, Equatable, Sendable {
    /// The dialog: title, tabs with the selected one, and the footer actions of the selected tab.
    public let dialog: NenDialogModel
    /// Rows of the selected tab that match the search, in display order.
    public let rows: [NenContentRow]
    /// The search text.
    public let search: String

    public init(dialog: NenDialogModel, rows: [NenContentRow], search: String) {
        self.dialog = dialog
        self.rows = rows
        self.search = search
    }
}

/// What the chart settings dialog shows.
public struct NenChartSettingsModel: Codable, Equatable, Sendable {
    /// The dialog: title, tabs with the selected one, and the footer actions `defaults`, `cancel` and `ok`.
    public let dialog: NenDialogModel
    /// Why the host could not save the settings or a template, until the dialog opens again; `null` when nothing failed.
    public let saveError: String?
    /// Sections of the selected tab, holding the rows that currently show.
    public let sections: [NenSection]
    /// Names of the saved templates.
    public let templates: [String]

    public init(dialog: NenDialogModel, saveError: String? = nil, sections: [NenSection], templates: [String]) {
        self.dialog = dialog
        self.saveError = saveError
        self.sections = sections
        self.templates = templates
    }

    private enum CodingKeys: String, CodingKey {
        case dialog
        case saveError = "save_error"
        case sections
        case templates
    }
}

/// An id of a chart toolbar item.
public enum NenChartToolbarItem: String, Codable, Equatable, Sendable, CaseIterable {
    /// Symbol.
    case symbol
    /// Timeframe.
    case timeframes
    /// Series.
    case mainSeries
    /// Scale.
    case yAxisType
    /// Indicators.
    case indicators
    /// Strategies button; the trading package adds it.
    case strategies
    /// Layout button; the trading package adds it.
    case layout
    /// Settings.
    case settings
}

/// A colour button of the toolbar with the popover that holds its picker.
public struct NenColorButtonModel: Codable, Equatable, Sendable {
    /// Which colour it edits: `lineColor` or `textColor`.
    public let id: String
    /// The popover that holds the picker.
    public let popover: NenPopoverModel
    /// The colour row the picker edits.
    public let row: NenRow
    /// The colour shown on the button.
    public let swatch: String

    public init(id: String, popover: NenPopoverModel, row: NenRow, swatch: String) {
        self.id = id
        self.popover = popover
        self.row = row
        self.swatch = swatch
    }
}

/// A test on another setting that decides whether a row shows.
public struct NenCondition: Codable, Equatable, Sendable {
    /// Value, or list of values, that makes the test pass.
    public let equals: NenJSON
    /// Dot path of the setting to test.
    public let path: String

    public init(equals: NenJSON, path: String) {
        self.equals = equals
        self.path = path
    }
}

/// One condition, or a list that must all pass.
public enum NenConditions: Codable, Equatable, Sendable {
    /// A single condition.
    case condition(NenCondition)
    /// Conditions that must all pass.
    case conditionList([NenCondition])

    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let value = try? c.decode(NenCondition.self) {
            self = .condition(value)
            return
        }
        if let value = try? c.decode([NenCondition].self) {
            self = .conditionList(value)
            return
        }
        throw DecodingError.typeMismatch(NenConditions.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "no variant matches"))
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .condition(let value):
            try c.encode(value)
        case .conditionList(let value):
            try c.encode(value)
        }
    }
}

/// One row of the series, indicators or strategies list.
public struct NenContentRow: Codable, Equatable, Sendable {
    /// Whether the series, indicator or strategy is on the chart.
    public let active: Bool
    /// What the row draws or calculates, or `null` when it has no description.
    public let description: String?
    /// Id of the row's Edit action, sent as the `press` id, or `null` when the row has none.
    public let editId: String?
    /// Id of the icon to draw, or `null` for none.
    public let icon: String?
    /// Unique row id; pressing the row sends it as the `press` id.
    public let id: String
    /// Short label, as the toolbar menus show it.
    public let label: String
    /// Full name of the row, or its label when it has none.
    public let name: String
    /// Heading the row sits under, or `null` for none.
    public let section: String?

    public init(active: Bool = false, description: String? = nil, editId: String? = nil, icon: String? = nil, id: String, label: String, name: String, section: String? = nil) {
        self.active = active
        self.description = description
        self.editId = editId
        self.icon = icon
        self.id = id
        self.label = label
        self.name = name
        self.section = section
    }

    private enum CodingKeys: String, CodingKey {
        case active
        case description
        case editId
        case icon
        case id
        case label
        case name
        case section
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.active = try c.decodeIfPresent(Bool.self, forKey: .active) ?? false
        self.description = try c.decodeIfPresent(String.self, forKey: .description)
        self.editId = try c.decodeIfPresent(String.self, forKey: .editId)
        self.icon = try c.decodeIfPresent(String.self, forKey: .icon)
        self.id = try c.decode(String.self, forKey: .id)
        self.label = try c.decode(String.self, forKey: .label)
        self.name = try c.decode(String.self, forKey: .name)
        self.section = try c.decodeIfPresent(String.self, forKey: .section)
    }
}

/// An id of a chart context menu item.
public enum NenContextMenuItem: String, Codable, Equatable, Sendable, CaseIterable {
    /// Remove drawing.
    case removeDrawing
    /// Remove all drawings.
    case removeAllDrawings
    /// Reset zoom.
    case resetZoom
    /// Settings.
    case settings
}

/// What the context menu shows.
public struct NenContextMenuModel: Codable, Equatable, Sendable {
    /// The menu; it is closed with no items until a context-menu request opens it.
    public let menu: NenMenuModel

    public init(menu: NenMenuModel) {
        self.menu = menu
    }
}

/// Control kind of a settings row.
public enum NenControlKind: String, Codable, Equatable, Sendable, CaseIterable {
    /// An on and off switch.
    case `switch`
    /// A colour picker.
    case color
    /// A choice among options.
    case select
    /// A number field.
    case number
    /// A slider.
    case slider
    /// A line style picker.
    case lineStyle
    /// A text field.
    case text
    /// A list of time-of-day ranges.
    case timeRanges
    /// A level with a switch, a value and a colour.
    case level
    /// A range of values with a switch.
    case intervalRange
    /// A grid of text cells.
    case table
}

/// An id of a crosshair menu entry.
public enum NenCrosshairAction: String, Codable, Equatable, Sendable, CaseIterable {
    /// Draw horizontal line at the price.
    case drawHorizontalLine
    /// Buy limit at the price.
    case buyLimit
    /// Sell limit at the price.
    case sellLimit
}

/// What the crosshair menu shows.
public struct NenCrosshairMenuModel: Codable, Equatable, Sendable {
    /// The menu; it is closed with no items until the crosshair plus button is clicked.
    public let menu: NenMenuModel
    /// The limit order chosen last, until the menu opens again; the host places it.
    public let order: NenCrosshairOrder?

    public init(menu: NenMenuModel, order: NenCrosshairOrder? = nil) {
        self.menu = menu
        self.order = order
    }
}

/// A limit order the trader asked for from the menu; the host places it.
public struct NenCrosshairOrder: Codable, Equatable, Sendable {
    /// Limit price, from the clicked point on the price scale.
    public let price: Double
    /// Order direction.
    public let side: NenCrosshairOrderSide

    public init(price: Double, side: NenCrosshairOrderSide) {
        self.price = price
        self.side = side
    }
}

/// Which way an order trades.
public enum NenCrosshairOrderSide: String, Codable, Equatable, Sendable, CaseIterable {
    /// Buy.
    case buy
    /// Sell.
    case sell
}

/// The chart's symbol and the feed it comes from.
public struct NenCurrentSymbol: Codable, Equatable, Sendable {
    /// Display name of the instrument.
    public let description: String?
    /// Id of the chart's feed.
    public let feed: String
    /// Text shown for the chart's feed.
    public let feedLabel: String
    /// Whether the symbol is a favourite.
    public let isFavourite: Bool
    /// Ticker of the chart's symbol.
    public let ticker: String

    public init(description: String? = nil, feed: String, feedLabel: String, isFavourite: Bool, ticker: String) {
        self.description = description
        self.feed = feed
        self.feedLabel = feedLabel
        self.isFavourite = isFavourite
        self.ticker = ticker
    }
}

/// The open group menu of the drawing bar.
public struct NenDrawingBarFlyout: Codable, Equatable, Sendable {
    /// The menu: its id is the group id and its items are the group's tools or the magnet modes; a tool group's sections each start with a divider whose label is the section title.
    public let menu: NenMenuModel

    public init(menu: NenMenuModel) {
        self.menu = menu
    }
}

/// An id of a drawing bar button.
public enum NenDrawingBarItem: String, Codable, Equatable, Sendable, CaseIterable {
    /// Cursor.
    case cursor
    /// A separator between groups of buttons.
    case divider
    /// Trend tools.
    case line
    /// Gann and Fibonacci.
    case fibonacci
    /// Patterns.
    case patterns
    /// Forecasting and measurement.
    case forecasting
    /// Geometric shapes.
    case shapes
    /// Annotation.
    case annotation
    /// Measure.
    case measure
    /// Magnet.
    case magnet
    /// Lock Drawings.
    case lock
    /// Hide Drawings.
    case visible
    /// Remove All Drawings.
    case removeAll
    /// Undo.
    case undo
    /// Redo.
    case redo
}

/// What the drawing bar shows.
public struct NenDrawingBarModel: Codable, Equatable, Sendable {
    /// Button that hides the bar.
    public let collapse: NenButtonModel
    /// Button beside a group that opens its menu.
    public let expand: NenButtonModel
    /// Button that shows the bar again.
    public let expandRail: NenButtonModel
    /// The open group menu, or `null` when none is open.
    public let flyout: NenDrawingBarFlyout?
    /// Items of the bar in display order; a group button shows its current tool's icon.
    public let items: [NenItem]
    /// Whether the bar shows.
    public let visible: Bool

    public init(collapse: NenButtonModel, expand: NenButtonModel, expandRail: NenButtonModel, flyout: NenDrawingBarFlyout? = nil, items: [NenItem], visible: Bool) {
        self.collapse = collapse
        self.expand = expand
        self.expandRail = expandRail
        self.flyout = flyout
        self.items = items
        self.visible = visible
    }

    private enum CodingKeys: String, CodingKey {
        case collapse
        case expand
        case expandRail = "expand_rail"
        case flyout
        case items
        case visible
    }
}

/// A drawing bar group of tools that opens as a flyout.
public enum NenDrawingGroup: String, Codable, Equatable, Sendable, CaseIterable {
    /// Trend tools.
    case line
    /// Gann and Fibonacci.
    case fibonacci
    /// Forecasting and measurement.
    case forecasting
    /// Geometric shapes.
    case shapes
    /// Annotation.
    case annotation
    /// Patterns.
    case patterns
}

/// What the drawing settings dialog shows.
public struct NenDrawingSettingsModel: Codable, Equatable, Sendable {
    /// The dialog: open state, the drawing's display name as title, the tabs that have rows, the selected tab and the Cancel and Ok actions.
    public let dialog: NenDialogModel
    /// Sections of the selected tab, each with the rows that currently show.
    public let sections: [NenSection]

    public init(dialog: NenDialogModel, sections: [NenSection]) {
        self.dialog = dialog
        self.sections = sections
    }
}

/// An id of a button or menu item of the drawing toolbar.
public enum NenDrawingToolbarItem: String, Codable, Equatable, Sendable, CaseIterable {
    /// Move toolbar.
    case handle
    /// Line color.
    case lineColor
    /// Text color.
    case textColor
    /// Line width.
    case lineWidth
    /// Line style.
    case lineStyle
    /// Settings.
    case settings
    /// Lock or unlock.
    case lock
    /// Delete.
    case remove
    /// More.
    case more
    /// Clone.
    case clone
    /// Hide.
    case hide
    /// Bring to front.
    case bringToFront
    /// Send to back.
    case sendToBack
}

/// What the drawing toolbar shows.
public struct NenDrawingToolbarModel: Codable, Equatable, Sendable {
    /// Bottom edge of the toolbar in pixels, above the time axis.
    public let bottomY: Double
    /// Horizontal centre of the toolbar in pixels, the middle of the main pane.
    public let centerX: Double
    /// The colour buttons with their pickers: line colour and, when the drawing has text, text colour.
    public let colors: [NenColorButtonModel]
    /// The handle the user drags to move the toolbar.
    public let handle: NenItem
    /// Buttons of the toolbar in display order.
    public let items: [NenItem]
    /// The menus the buttons of kind menu open: line width, line style and more.
    public let menus: [NenMenuModel]
    /// How far the user dragged the toolbar from its default place.
    public let offset: NenOffset
    /// Whether a finished drawing is selected, so the toolbar shows.
    public let shown: Bool

    public init(bottomY: Double, centerX: Double, colors: [NenColorButtonModel], handle: NenItem, items: [NenItem], menus: [NenMenuModel], offset: NenOffset, shown: Bool) {
        self.bottomY = bottomY
        self.centerX = centerX
        self.colors = colors
        self.handle = handle
        self.items = items
        self.menus = menus
        self.offset = offset
        self.shown = shown
    }

    private enum CodingKeys: String, CodingKey {
        case bottomY = "bottom_y"
        case centerX = "center_x"
        case colors
        case handle
        case items
        case menus
        case offset
        case shown
    }
}

/// A toolbar item an extension adds, with the entries it shows and its share of the indicators menu.
public struct NenEntryRegistration: Codable, Equatable, Sendable {
    /// The entries the item shows; the item is not placed when omitted.
    public let entries: [NenToolbarEntry]?
    /// Indicator names the indicators menu leaves out.
    public let hiddenIndicators: [String]
    /// Id of the toolbar item this registration handles.
    public let id: String
    /// Items the indicators menu lists after its own sections; a divider item with a label starts a titled section.
    public let indicatorItems: [NenItem]

    public init(entries: [NenToolbarEntry]? = nil, hiddenIndicators: [String] = [], id: String, indicatorItems: [NenItem] = []) {
        self.entries = entries
        self.hiddenIndicators = hiddenIndicators
        self.id = id
        self.indicatorItems = indicatorItems
    }

    private enum CodingKeys: String, CodingKey {
        case entries
        case hiddenIndicators
        case id
        case indicatorItems
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.entries = try c.decodeIfPresent([NenToolbarEntry].self, forKey: .entries)
        self.hiddenIndicators = try c.decodeIfPresent([String].self, forKey: .hiddenIndicators) ?? []
        self.id = try c.decode(String.self, forKey: .id)
        self.indicatorItems = try c.decodeIfPresent([NenItem].self, forKey: .indicatorItems) ?? []
    }
}

/// A symbol the user starred: a ticker on one feed.
public struct NenFavouriteEntry: Codable, Equatable, Sendable {
    /// Currency the prices are quoted in.
    public let currency: String?
    /// Display name of the instrument.
    public let description: String?
    /// Id of the feed the ticker belongs to.
    public let feed: String
    /// Ticker the data loader is asked for.
    public let ticker: String

    public init(currency: String? = nil, description: String? = nil, feed: String, ticker: String) {
        self.currency = currency
        self.description = description
        self.feed = feed
        self.ticker = ticker
    }
}

/// A data feed the host has registered.
public struct NenFeedEntry: Codable, Equatable, Sendable {
    /// Feed id.
    public let id: String
    /// Text shown for the feed.
    public let label: String

    public init(id: String, label: String) {
        self.id = id
        self.label = label
    }
}

/// What the loading view shows.
public struct NenLoadingViewModel: Codable, Equatable, Sendable {
    /// Height of the main pane in pixels.
    public let height: Double
    /// Whether the view shows because the first load failed.
    public let isFailed: Bool
    /// Text of the view: the loading text, or the error text when failed.
    public let label: String
    /// Left edge of the main pane in pixels.
    public let left: Double
    /// Top edge of the main pane in pixels.
    public let top: Double
    /// Whether the view shows: during any first-page (`init`) load, which includes a symbol or period change and a go-to-date jump, or after such a load failed.
    public let visible: Bool
    /// Width of the main pane in pixels.
    public let width: Double

    public init(height: Double, isFailed: Bool, label: String, left: Double, top: Double, visible: Bool, width: Double) {
        self.height = height
        self.isFailed = isFailed
        self.label = label
        self.left = left
        self.top = top
        self.visible = visible
        self.width = width
    }

    private enum CodingKeys: String, CodingKey {
        case height
        case isFailed = "is_failed"
        case label
        case left
        case top
        case visible
        case width
    }
}

/// A chart type an extension adds to the chart type menu.
public struct NenMainSeriesTypeRegistration: Codable, Equatable, Sendable {
    /// Icon id shown beside the text, and on the menu button while the type is selected.
    public let icon: String?
    /// Text shown in the menu.
    public let label: String
    /// Licence tier a chart needs for the type to list (`pro` or `trading`); every chart lists it when omitted.
    public let tier: String?
    /// Main series kind the entry selects.
    public let type: String

    public init(icon: String? = nil, label: String, tier: String? = nil, type: String) {
        self.icon = icon
        self.label = label
        self.tier = tier
        self.type = type
    }
}

/// A path a settings row holds and the settings document path it is stored at.
public struct NenMappedPath: Codable, Equatable, Sendable {
    /// The path the row holds.
    public let name: String
    /// The settings document path the held path is stored at.
    public let target: String

    public init(name: String, target: String) {
        self.name = name
        self.target = target
    }
}

/// One market a data feed lists.
public struct NenMarketEntry: Codable, Equatable, Sendable {
    /// Currency the prices are quoted in.
    public let currency: String?
    /// Display name of the instrument.
    public let description: String?
    /// Ticker the data loader is asked for.
    public let ticker: String

    public init(currency: String? = nil, description: String? = nil, ticker: String) {
        self.currency = currency
        self.description = description
        self.ticker = ticker
    }
}

/// What the note editor shows.
public struct NenNoteEditorModel: Codable, Equatable, Sendable {
    /// Text of the cancel button.
    public let cancelLabel: String
    /// Whether the editor is open; it opens when a text drawing is placed or double-clicked.
    public let open: Bool
    /// Placeholder of the empty text field.
    public let placeholder: String
    /// Text of the save button.
    public let saveLabel: String
    /// Current text of the draft.
    public let text: String
    /// Label of the drawing being edited.
    public let title: String

    public init(cancelLabel: String, open: Bool, placeholder: String, saveLabel: String, text: String, title: String) {
        self.cancelLabel = cancelLabel
        self.open = open
        self.placeholder = placeholder
        self.saveLabel = saveLabel
        self.text = text
        self.title = title
    }

    private enum CodingKeys: String, CodingKey {
        case cancelLabel = "cancel_label"
        case open
        case placeholder
        case saveLabel = "save_label"
        case text
        case title
    }
}

/// A shift of the toolbar from its default place, in pixels.
public struct NenOffset: Codable, Equatable, Sendable {
    /// Horizontal shift in pixels.
    public let x: Double
    /// Vertical shift in pixels.
    public let y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

/// How new points snap to bar prices.
public enum NenOverlayMode: String, Codable, Equatable, Sendable, CaseIterable {
    /// No snapping.
    case normal
    /// Snaps to a bar high or low when within the mode sensitivity.
    case weakMagnet = "weak_magnet"
    /// Always snaps to the nearest bar high or low.
    case strongMagnet = "strong_magnet"
}

/// Bar period such as 5 minutes.
public struct NenPeriod: Codable, Equatable, Sendable {
    /// Number of units per bar.
    public let span: Int
    /// Unit of the period.
    public let type: NenPeriodType

    public init(span: Int, type: NenPeriodType) {
        self.span = span
        self.type = type
    }
}

/// Unit of a bar period.
public enum NenPeriodType: String, Codable, Equatable, Sendable, CaseIterable {
    /// Seconds.
    case second
    /// Minutes.
    case minute
    /// Hours.
    case hour
    /// Days.
    case day
    /// Weeks.
    case week
    /// Months.
    case month
    /// Years.
    case year
}

/// One row of the settings dialog: a label and a control bound to a path in the settings document.
public struct NenRowSpec: Codable, Equatable, Sendable {
    /// Control kind to draw.
    public let control: NenControlKind
    /// Dot path of the setting whose value shows while this one is unset.
    public let fallback: String?
    /// Unique row id.
    public let id: String
    /// Text shown beside the control.
    public let label: String
    /// Highest value of a numeric control.
    public let max: Double?
    /// Lowest value of a numeric control.
    public let min: Double?
    /// Whether the setting may be unset, which the control shows as automatic.
    public let nullable: Bool
    /// Choices of a select row.
    public let options: [NenSelectOption]?
    /// Dot path of the setting the control reads and writes.
    public let path: String
    /// Dot path of a list setting; the row repeats once per entry, with `{index}` and `{number}` replaced in its id, label and path.
    public let `repeat`: String?
    /// Title of the section the row is listed under; defaults to the capitalised tab name.
    public let section: String?
    /// Condition, or conditions, that must pass for the row to show.
    public let showWhen: NenConditions?
    /// Increment of a numeric control.
    public let step: Double?

    public init(control: NenControlKind, fallback: String? = nil, id: String, label: String, max: Double? = nil, min: Double? = nil, nullable: Bool = false, options: [NenSelectOption]? = nil, path: String, `repeat`: String? = nil, section: String? = nil, showWhen: NenConditions? = nil, step: Double? = nil) {
        self.control = control
        self.fallback = fallback
        self.id = id
        self.label = label
        self.max = max
        self.min = min
        self.nullable = nullable
        self.options = options
        self.path = path
        self.`repeat` = `repeat`
        self.section = section
        self.showWhen = showWhen
        self.step = step
    }

    private enum CodingKeys: String, CodingKey {
        case control
        case fallback
        case id
        case label
        case max
        case min
        case nullable
        case options
        case path
        case `repeat`
        case section
        case showWhen
        case step
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.control = try c.decode(NenControlKind.self, forKey: .control)
        self.fallback = try c.decodeIfPresent(String.self, forKey: .fallback)
        self.id = try c.decode(String.self, forKey: .id)
        self.label = try c.decode(String.self, forKey: .label)
        self.max = try c.decodeIfPresent(Double.self, forKey: .max)
        self.min = try c.decodeIfPresent(Double.self, forKey: .min)
        self.nullable = try c.decodeIfPresent(Bool.self, forKey: .nullable) ?? false
        self.options = try c.decodeIfPresent([NenSelectOption].self, forKey: .options)
        self.path = try c.decode(String.self, forKey: .path)
        self.`repeat` = try c.decodeIfPresent(String.self, forKey: .`repeat`)
        self.section = try c.decodeIfPresent(String.self, forKey: .section)
        self.showWhen = try c.decodeIfPresent(NenConditions.self, forKey: .showWhen)
        self.step = try c.decodeIfPresent(Double.self, forKey: .step)
    }
}

/// What the scroll-to-latest button shows.
public struct NenScrollButtonModel: Codable, Equatable, Sendable {
    /// Accessible name of the button.
    public let label: String
    /// Left edge in pixels.
    public let left: Double
    /// Whether presses go through to the chart because the crosshair owns the gesture.
    public let passThrough: Bool
    /// Width and height in pixels.
    public let size: Double
    /// Top edge in pixels.
    public let top: Double
    /// Whether the button shows.
    public let visible: Bool

    public init(label: String, left: Double, passThrough: Bool, size: Double, top: Double, visible: Bool) {
        self.label = label
        self.left = left
        self.passThrough = passThrough
        self.size = size
        self.top = top
        self.visible = visible
    }

    private enum CodingKeys: String, CodingKey {
        case label
        case left
        case passThrough = "pass_through"
        case size
        case top
        case visible
    }
}

/// A named settings document the user saved.
public struct NenSettingsTemplate: Codable, Equatable, Sendable {
    /// The saved settings document.
    public let document: NenJSON
    /// Template name.
    public let name: String

    public init(document: NenJSON, name: String) {
        self.document = document
        self.name = name
    }
}

/// Every store a chrome registry can hold, one per chrome piece.
public enum NenStoreKind: String, Codable, Equatable, Sendable, CaseIterable {
    /// The chart toolbar.
    case toolbar
    /// The symbol picker opened from the toolbar.
    case symbolPicker
    /// The button that scrolls back to the latest bar.
    case scrollButton
    /// The view that covers the chart while its first page loads.
    case loadingView
    /// The editor for the note of a drawing.
    case noteEditor
    /// The bar of drawing tools beside the chart.
    case drawingBar
    /// The toolbar shown for the selected drawing.
    case drawingToolbar
    /// The context menu of the chart and of drawings.
    case contextMenu
    /// The menu shown at the crosshair.
    case crosshairMenu
    /// The chart settings dialog.
    case chartSettings
    /// The settings dialog of one drawing.
    case drawingSettings
    /// The dialog that lists series, indicators and strategies.
    case chartContentsDialog
    /// The multi-chart layout and its split view.
    case layout
    /// The strategy tester.
    case strategyTester
    /// The backtest results panel.
    case resultsPanel
    /// The Pine inputs panel.
    case pineInputs
}

/// What the symbol picker shows.
public struct NenSymbolPickerModel: Codable, Equatable, Sendable {
    /// The chart's symbol, or absent when the chart has none.
    public let current: NenCurrentSymbol?
    /// Registered feeds, led by the Favourites feed once favourites are loaded; the active one is the feed being browsed.
    public let feeds: [NenItem]
    /// Whether the host has sent `setFavourites`; the Favourites tab and the stars show only then.
    public let hasFavourites: Bool
    /// Id of the market the keyboard has selected, if any.
    public let highlighted: String?
    /// Markets of the browsed feed matching the search, at most 200; the active one is the chart's symbol. On the Favourites feed an item id is `feed:ticker`.
    public let markets: [NenItem]
    /// Loading, error or empty text shown instead of the markets, or `null` when markets show.
    public let message: String?
    /// Whether the picker is open.
    public let open: Bool
    /// The parts of each listed market, in the order of `markets`.
    public let rows: [NenSymbolRow]?
    /// Text typed in the search field.
    public let search: String

    public init(current: NenCurrentSymbol? = nil, feeds: [NenItem], hasFavourites: Bool, highlighted: String? = nil, markets: [NenItem], message: String? = nil, open: Bool, rows: [NenSymbolRow]? = nil, search: String) {
        self.current = current
        self.feeds = feeds
        self.hasFavourites = hasFavourites
        self.highlighted = highlighted
        self.markets = markets
        self.message = message
        self.open = open
        self.rows = rows
        self.search = search
    }
}

/// The parts of one listed market, for drawing its row.
public struct NenSymbolRow: Codable, Equatable, Sendable {
    /// Display name of the instrument.
    public let description: String?
    /// Id of the feed that lists the market.
    public let feed: String
    /// Id of the matching item in `markets`.
    public let id: String
    /// Whether the market is a favourite.
    public let isFavourite: Bool
    /// Ticker of the market.
    public let ticker: String
    /// Text shown for the market's feed; set only on the Favourites feed.
    public let venue: String?

    public init(description: String? = nil, feed: String, id: String, isFavourite: Bool, ticker: String, venue: String? = nil) {
        self.description = description
        self.feed = feed
        self.id = id
        self.isFavourite = isFavourite
        self.ticker = ticker
        self.venue = venue
    }
}

/// How the timeframes item shows its periods.
public enum NenTimeframesDisplay: String, Codable, Equatable, Sendable, CaseIterable {
    /// A chip row.
    case row
    /// A dropdown menu.
    case menu
    /// Pinned chips plus a dropdown for the rest.
    case split
}

/// One slot of the chart toolbar: a button, the symbol, a row of chips, a menu button, a divider or a spacer. The series and Indicators buttons are plain buttons that open the series, indicators and strategies dialog.
public struct NenToolbarEntry: Codable, Equatable, Sendable {
    /// The choices of a chips slot, side by side; empty for any other slot.
    public let chips: [NenItem]
    /// Whether a button or menu button shows only its icon, never its text.
    public let iconOnly: Bool
    /// The slot's own item; for a menu it is the button that opens the menu.
    public let item: NenItem
    /// The menu a menu button opens, or `null` for any other slot.
    public let menu: NenMenuModel?
    /// Whether pressing the button opens a menu or dialog another piece draws, so the button shows a chevron as a menu button does.
    public let opensMenu: Bool

    public init(chips: [NenItem] = [], iconOnly: Bool = false, item: NenItem, menu: NenMenuModel? = nil, opensMenu: Bool = false) {
        self.chips = chips
        self.iconOnly = iconOnly
        self.item = item
        self.menu = menu
        self.opensMenu = opensMenu
    }

    private enum CodingKeys: String, CodingKey {
        case chips
        case iconOnly
        case item
        case menu
        case opensMenu
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.chips = try c.decodeIfPresent([NenItem].self, forKey: .chips) ?? []
        self.iconOnly = try c.decodeIfPresent(Bool.self, forKey: .iconOnly) ?? false
        self.item = try c.decode(NenItem.self, forKey: .item)
        self.menu = try c.decodeIfPresent(NenMenuModel.self, forKey: .menu)
        self.opensMenu = try c.decodeIfPresent(Bool.self, forKey: .opensMenu) ?? false
    }
}

/// One toolbar entry the host configures: a built-in item id, or an item with options.
public enum NenToolbarItemConfig: Codable, Equatable, Sendable {
    /// The id of a built-in item or of a registered entry.
    case text(String)
    /// An item with options.
    case toolbarItemOptions(NenToolbarItemOptions)

    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let value = try? c.decode(String.self) {
            self = .text(value)
            return
        }
        if let value = try? c.decode(NenToolbarItemOptions.self) {
            self = .toolbarItemOptions(value)
            return
        }
        throw DecodingError.typeMismatch(NenToolbarItemConfig.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "no variant matches"))
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .text(let value):
            try c.encode(value)
        case .toolbarItemOptions(let value):
            try c.encode(value)
        }
    }
}

/// A chart toolbar item with options, or a host-added button.
public struct NenToolbarItemOptions: Codable, Equatable, Sendable {
    /// For `indicators`: the indicators offered; every listed indicator when omitted.
    public let catalogue: [NenCatalogueEntry]?
    /// For `timeframes`: how periods are shown; the configured default when omitted.
    public let display: NenTimeframesDisplay?
    /// Icon id of a host-added button.
    public let icon: String?
    /// Id of the built-in item, or unique id of the host-added button.
    public let id: String
    /// Text of a host-added button; its presence makes the item a host-added button.
    public let label: String?
    /// For `timeframes` with `split`: the periods shown as chips.
    public let pinned: [NenPeriod]

    public init(catalogue: [NenCatalogueEntry]? = nil, display: NenTimeframesDisplay? = nil, icon: String? = nil, id: String, label: String? = nil, pinned: [NenPeriod] = []) {
        self.catalogue = catalogue
        self.display = display
        self.icon = icon
        self.id = id
        self.label = label
        self.pinned = pinned
    }

    private enum CodingKeys: String, CodingKey {
        case catalogue
        case display
        case icon
        case id
        case label
        case pinned
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.catalogue = try c.decodeIfPresent([NenCatalogueEntry].self, forKey: .catalogue)
        self.display = try c.decodeIfPresent(NenTimeframesDisplay.self, forKey: .display)
        self.icon = try c.decodeIfPresent(String.self, forKey: .icon)
        self.id = try c.decode(String.self, forKey: .id)
        self.label = try c.decodeIfPresent(String.self, forKey: .label)
        self.pinned = try c.decodeIfPresent([NenPeriod].self, forKey: .pinned) ?? []
    }
}

/// What the chart toolbar shows.
public struct NenToolbarModel: Codable, Equatable, Sendable {
    /// Slots of the toolbar in display order.
    public let items: [NenToolbarEntry]
    /// Id of the menu that is open, or `null` when none is.
    public let openMenu: String?

    public init(items: [NenToolbarEntry], openMenu: String? = nil) {
        self.items = items
        self.openMenu = openMenu
    }
}

/// An indicator in a given pane.
public struct NenCatalogueEntryObject: Codable, Equatable, Sendable {
    /// Registered indicator name.
    public let name: String
    /// Id of the pane.
    public let paneId: String

    public init(name: String, paneId: String) {
        self.name = name
        self.paneId = paneId
    }
}

/// An action a host sends to the toolbar store.
public enum NenToolbarAction: Encodable, Equatable, Sendable {
    /// Sets the toolbar's configuration; each omitted field keeps its value.
    case configure(defaultTimeframesDisplay: NenTimeframesDisplay? = nil, icons: [String: String]? = nil, items: [NenToolbarItemConfig]? = nil, labels: [String: String]? = nil, timeframes: [NenPeriod]? = nil)
    /// Adds or replaces the registration of an extension toolbar item.
    case registerEntry(registration: NenEntryRegistration)
    /// Adds or replaces a chart type in the chart type menu.
    case registerMainSeriesType(registration: NenMainSeriesTypeRegistration)
    /// Tells the toolbar whether a symbol picker is available; without one the symbol item is disabled.
    case setSymbolPicker(available: Bool)
    /// Opens the menu with `id`, or closes it when it is open.
    case toggleMenu(id: String)
    /// Closes the menu with `id` when it is open.
    case closeMenu(id: String)
    /// Chooses the menu option or chip with `id`, and closes the open menu.
    case pick(id: String)
    /// Presses the button, symbol or host-added item with `id`. Settings opens through the `openSettings` event; the drawing bar toggle, the symbol, host-added items and registered options emit `itemPress` with store `toolbar`, the id and the anchor when given; undo and redo send their command.
    case press(anchor: NenAnchorRect? = nil, id: String)

    /// The store these actions go to.
    public static var kind: NenStoreKind { .toolbar }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case defaultTimeframesDisplay
        case icons
        case items
        case labels
        case timeframes
        case registration
        case available
        case id
        case anchor
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .configure(let defaultTimeframesDisplay, let icons, let items, let labels, let timeframes):
            try c.encode("configure", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(defaultTimeframesDisplay, forKey: .defaultTimeframesDisplay)
            try args.encodeIfPresent(icons, forKey: .icons)
            try args.encodeIfPresent(items, forKey: .items)
            try args.encodeIfPresent(labels, forKey: .labels)
            try args.encodeIfPresent(timeframes, forKey: .timeframes)
        case .registerEntry(let registration):
            try c.encode("registerEntry", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(registration, forKey: .registration)
        case .registerMainSeriesType(let registration):
            try c.encode("registerMainSeriesType", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(registration, forKey: .registration)
        case .setSymbolPicker(let available):
            try c.encode("setSymbolPicker", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(available, forKey: .available)
        case .toggleMenu(let id):
            try c.encode("toggleMenu", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .closeMenu(let id):
            try c.encode("closeMenu", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .pick(let id):
            try c.encode("pick", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .press(let anchor, let id):
            try c.encode("press", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(anchor, forKey: .anchor)
            try args.encode(id, forKey: .id)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the symbolPicker store.
public enum NenSymbolPickerAction: Encodable, Equatable, Sendable {
    /// Sets the registered feeds.
    case configure(feeds: [NenFeedEntry])
    /// Opens or closes the picker.
    case setOpen(open: Bool)
    /// Replaces the search text and starts a new search.
    case setSearch(text: String)
    /// Browses another feed and starts a new search.
    case browseFeed(id: String)
    /// Delivers the markets a search found; an answer to a search that is no longer current is ignored.
    case searchResults(feed: String, markets: [NenMarketEntry], search: String)
    /// Reports that a search failed; an answer to a search that is no longer current is ignored.
    case searchFailed(feed: String, message: String, search: String)
    /// Moves the keyboard selection by `step` markets, stopping at the first and last.
    case moveSelection(step: Int)
    /// Picks the market the keyboard has selected.
    case pickHighlighted
    /// Picks the market with this item id.
    case pick(ticker: String)
    /// Loads the favourites the host saved.
    case setFavourites(entries: [NenFavouriteEntry])
    /// Adds the ticker of a feed to the favourites, or removes it when it is one.
    case toggleFavourite(feed: String, ticker: String)

    /// The store these actions go to.
    public static var kind: NenStoreKind { .symbolPicker }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case feeds
        case open
        case text
        case id
        case feed
        case markets
        case search
        case message
        case step
        case ticker
        case entries
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .configure(let feeds):
            try c.encode("configure", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(feeds, forKey: .feeds)
        case .setOpen(let open):
            try c.encode("setOpen", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(open, forKey: .open)
        case .setSearch(let text):
            try c.encode("setSearch", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(text, forKey: .text)
        case .browseFeed(let id):
            try c.encode("browseFeed", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .searchResults(let feed, let markets, let search):
            try c.encode("searchResults", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(feed, forKey: .feed)
            try args.encode(markets, forKey: .markets)
            try args.encode(search, forKey: .search)
        case .searchFailed(let feed, let message, let search):
            try c.encode("searchFailed", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(feed, forKey: .feed)
            try args.encode(message, forKey: .message)
            try args.encode(search, forKey: .search)
        case .moveSelection(let step):
            try c.encode("moveSelection", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(step, forKey: .step)
        case .pickHighlighted:
            try c.encode("pickHighlighted", forKey: .action)
        case .pick(let ticker):
            try c.encode("pick", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(ticker, forKey: .ticker)
        case .setFavourites(let entries):
            try c.encode("setFavourites", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(entries, forKey: .entries)
        case .toggleFavourite(let feed, let ticker):
            try c.encode("toggleFavourite", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(feed, forKey: .feed)
            try args.encode(ticker, forKey: .ticker)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the scrollButton store.
public enum NenScrollButtonAction: Encodable, Equatable, Sendable {
    /// Presses the button.
    case press

    /// The store these actions go to.
    public static var kind: NenStoreKind { .scrollButton }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .press:
            try c.encode("press", forKey: .action)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the noteEditor store.
public enum NenNoteEditorAction: Encodable, Equatable, Sendable {
    /// Replaces the draft text.
    case setText(text: String)
    /// Stores the trimmed draft on the drawing and closes. A newly placed drawing left empty is removed, except for tools that allow empty text.
    case save
    /// Closes and drops the draft. A newly placed drawing that never had text is removed, except for tools that allow empty text.
    case cancel

    /// The store these actions go to.
    public static var kind: NenStoreKind { .noteEditor }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case text
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .setText(let text):
            try c.encode("setText", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(text, forKey: .text)
        case .save:
            try c.encode("save", forKey: .action)
        case .cancel:
            try c.encode("cancel", forKey: .action)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the drawingBar store.
public enum NenDrawingBarAction: Encodable, Equatable, Sendable {
    /// Sets the entries of the bar, in display order; the default table applies until then.
    case configure(items: [NenConfiguredItem])
    /// Presses the button with this id: a tool, a group's current tool, cursor, measure, magnet, lock, visible, removeAll, undo, redo, collapse or expandRail. A host-added item raises `itemPress` with store `drawingBar` and its id.
    case press(id: String)
    /// Picks a tool from a group menu: the group remembers it and the tool starts drawing.
    case pickTool(group: String, tool: String)
    /// Opens the menu of a group or the magnet, or closes it when it is open.
    case toggleGroup(id: String)
    /// Opens the menu of a group or the magnet, and keeps it open when it already is.
    case openGroup(id: String)
    /// Closes the menu of this group when it is the open one.
    case closeGroup(id: String)
    /// Sets the magnet mode and closes the magnet menu.
    case setMagnetMode(mode: NenOverlayMode)

    /// The store these actions go to.
    public static var kind: NenStoreKind { .drawingBar }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case items
        case id
        case group
        case tool
        case mode
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .configure(let items):
            try c.encode("configure", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(items, forKey: .items)
        case .press(let id):
            try c.encode("press", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .pickTool(let group, let tool):
            try c.encode("pickTool", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(group, forKey: .group)
            try args.encode(tool, forKey: .tool)
        case .toggleGroup(let id):
            try c.encode("toggleGroup", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .openGroup(let id):
            try c.encode("openGroup", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .closeGroup(let id):
            try c.encode("closeGroup", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .setMagnetMode(let mode):
            try c.encode("setMagnetMode", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(mode, forKey: .mode)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the drawingToolbar store.
public enum NenDrawingToolbarAction: Encodable, Equatable, Sendable {
    /// Sets how far the user dragged the toolbar.
    case setOffset(offset: NenOffset)
    /// Opens the menu or colour popover `id`, or closes it when it is open.
    case toggle(id: String)
    /// Closes the menu or colour popover `id` when it is open.
    case close(id: String)
    /// Presses a button: `settings`, `lock` or `remove`.
    case press(id: String)
    /// Picks an item of an open menu: `width-N`, `style-NAME`, `clone`, `hide`, `bringToFront` or `sendToBack`.
    case choose(id: String)
    /// Changes a colour of the selected drawing while its picker is open.
    case setColor(id: String, value: String)

    /// The store these actions go to.
    public static var kind: NenStoreKind { .drawingToolbar }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case offset
        case id
        case value
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .setOffset(let offset):
            try c.encode("setOffset", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(offset, forKey: .offset)
        case .toggle(let id):
            try c.encode("toggle", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .close(let id):
            try c.encode("close", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .press(let id):
            try c.encode("press", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .choose(let id):
            try c.encode("choose", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .setColor(let id, let value):
            try c.encode("setColor", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
            try args.encode(value, forKey: .value)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the contextMenu store.
public enum NenContextMenuAction: Encodable, Equatable, Sendable {
    /// Sets the items to show, in display order; the default table is used until then.
    case configure(items: [NenConfiguredItem])
    /// Opens the menu at a point for a drawing or for the chart.
    case open(overlayId: String? = nil, x: Double, y: Double)
    /// Runs the item with this id and closes the menu.
    case pick(id: String)
    /// Closes the menu.
    case dismiss

    /// The store these actions go to.
    public static var kind: NenStoreKind { .contextMenu }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case items
        case overlayId
        case x
        case y
        case id
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .configure(let items):
            try c.encode("configure", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(items, forKey: .items)
        case .open(let overlayId, let x, let y):
            try c.encode("open", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(overlayId, forKey: .overlayId)
            try args.encode(x, forKey: .x)
            try args.encode(y, forKey: .y)
        case .pick(let id):
            try c.encode("pick", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .dismiss:
            try c.encode("dismiss", forKey: .action)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the crosshairMenu store.
public enum NenCrosshairMenuAction: Encodable, Equatable, Sendable {
    /// Sets whether the host takes limit orders and which items it adds.
    case configure(hasOrders: Bool, hostItems: [NenHostItem]? = nil)
    /// Runs the item with this id and closes the menu.
    case pick(id: String)
    /// Closes the menu.
    case dismiss

    /// The store these actions go to.
    public static var kind: NenStoreKind { .crosshairMenu }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case hasOrders
        case hostItems
        case id
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .configure(let hasOrders, let hostItems):
            try c.encode("configure", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(hasOrders, forKey: .hasOrders)
            try args.encodeIfPresent(hostItems, forKey: .hostItems)
        case .pick(let id):
            try c.encode("pick", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .dismiss:
            try c.encode("dismiss", forKey: .action)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the chartSettings store.
public enum NenChartSettingsAction: Encodable, Equatable, Sendable {
    /// Opens the dialog at `tab`, or switches to `tab` when it is open. A host sends it when the chart raises `openSettings`.
    case open(tab: String)
    /// Dismisses the dialog the way Escape does: the same as `cancel`.
    case close
    /// Selects the tab with this id.
    case selectTab(tab: String)
    /// Writes `value` to the setting the row with this id is bound to; the chart shows it at once.
    case change(row: String, value: NenJSON)
    /// Adds a time range after the last one of a time ranges row, up to 5 ranges.
    case addRange(row: String)
    /// Removes the time range at `index` of a time ranges row, keeping at least one.
    case removeRange(index: Int, row: String)
    /// Sets one end of a time range from clock text such as `09:30`; text that is not a clock time changes nothing.
    case editRange(clock: String, index: Int, row: String, side: Int)
    /// Resizes a table row; each count is held between 1 and 20 and cells already typed stay.
    case resizeTable(cols: Int, row: String, rows: Int)
    /// Sets the text of one cell of a table row.
    case setCell(col: Int, line: Int, row: String, text: String)
    /// Resets the working settings to the defaults.
    case defaults
    /// Restores the settings the dialog opened with and closes it.
    case cancel
    /// Keeps the working settings and closes the dialog.
    case ok
    /// Saves the working settings as a template called `name`, replacing any with that name, and raises `saveSettingsTemplate { name, document }` for the host to persist.
    case saveTemplate(name: String)
    /// Applies the saved template called `name` to the working settings.
    case applyTemplate(name: String)
    /// Deletes the saved template called `name` and raises `deleteSettingsTemplate { name }` for the host to persist.
    case deleteTemplate(name: String)
    /// Replaces the saved templates with those the host holds. A host sends it when it attaches and after a template save or delete fails.
    case loadTemplates(templates: [NenSettingsTemplate])
    /// Shows `message` in the dialog as the reason a save failed, or clears it when `null`. The error also clears when the dialog opens.
    case setSaveError(message: String? = nil)
    /// Lists `rows` under the tab `tab`, adding to a built-in tab or starting a new one, replacing rows registered earlier for the same tab.
    case registerRows(rows: [NenRowSpec], tab: String, tier: String? = nil)
    /// Sets host options for the dialog. `hiddenTabs` lists tab ids to remove, with their rows, from every dialog; absent leaves the hidden tabs as they are.
    case configure(hiddenTabs: [String]? = nil)

    /// The store these actions go to.
    public static var kind: NenStoreKind { .chartSettings }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case tab
        case row
        case value
        case index
        case clock
        case side
        case cols
        case rows
        case col
        case line
        case text
        case name
        case templates
        case message
        case tier
        case hiddenTabs
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .open(let tab):
            try c.encode("open", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(tab, forKey: .tab)
        case .close:
            try c.encode("close", forKey: .action)
        case .selectTab(let tab):
            try c.encode("selectTab", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(tab, forKey: .tab)
        case .change(let row, let value):
            try c.encode("change", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(row, forKey: .row)
            try args.encode(value, forKey: .value)
        case .addRange(let row):
            try c.encode("addRange", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(row, forKey: .row)
        case .removeRange(let index, let row):
            try c.encode("removeRange", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(index, forKey: .index)
            try args.encode(row, forKey: .row)
        case .editRange(let clock, let index, let row, let side):
            try c.encode("editRange", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(clock, forKey: .clock)
            try args.encode(index, forKey: .index)
            try args.encode(row, forKey: .row)
            try args.encode(side, forKey: .side)
        case .resizeTable(let cols, let row, let rows):
            try c.encode("resizeTable", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(cols, forKey: .cols)
            try args.encode(row, forKey: .row)
            try args.encode(rows, forKey: .rows)
        case .setCell(let col, let line, let row, let text):
            try c.encode("setCell", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(col, forKey: .col)
            try args.encode(line, forKey: .line)
            try args.encode(row, forKey: .row)
            try args.encode(text, forKey: .text)
        case .defaults:
            try c.encode("defaults", forKey: .action)
        case .cancel:
            try c.encode("cancel", forKey: .action)
        case .ok:
            try c.encode("ok", forKey: .action)
        case .saveTemplate(let name):
            try c.encode("saveTemplate", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(name, forKey: .name)
        case .applyTemplate(let name):
            try c.encode("applyTemplate", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(name, forKey: .name)
        case .deleteTemplate(let name):
            try c.encode("deleteTemplate", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(name, forKey: .name)
        case .loadTemplates(let templates):
            try c.encode("loadTemplates", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(templates, forKey: .templates)
        case .setSaveError(let message):
            try c.encode("setSaveError", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(message, forKey: .message)
        case .registerRows(let rows, let tab, let tier):
            try c.encode("registerRows", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(rows, forKey: .rows)
            try args.encode(tab, forKey: .tab)
            try args.encodeIfPresent(tier, forKey: .tier)
        case .configure(let hiddenTabs):
            try c.encode("configure", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encodeIfPresent(hiddenTabs, forKey: .hiddenTabs)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the drawingSettings store.
public enum NenDrawingSettingsAction: Encodable, Equatable, Sendable {
    /// Opens the dialog for the drawing with this id; does nothing while a drawing is being edited or when no drawing has the id. A host calls it when the chart raises `openDrawingSettings`.
    case open(id: String, precision: Int? = nil)
    /// Selects a tab by id.
    case selectTab(tab: String)
    /// Writes the value of a row into the drawing; the chart shows it at once. The value has the shape of the row's control: a level is `{ visible, value, color }`, an interval range `{ visible, from, to }`, a table `{ rows, cols, cells }`.
    case change(row: String, value: NenJSON)
    /// Keeps the edits as one undo step, remembers the styles as the tool's defaults and closes the dialog.
    case ok
    /// Restores the styles and points the drawing had when the dialog opened and closes it.
    case cancel
    /// Answers the `barTimestampRequest` event raised after a bar index changed.
    case barTimestamp(dataIndex: Double, point: Int, timestamp: Double? = nil)

    /// The store these actions go to.
    public static var kind: NenStoreKind { .drawingSettings }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case id
        case precision
        case tab
        case row
        case value
        case dataIndex
        case point
        case timestamp
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .open(let id, let precision):
            try c.encode("open", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
            try args.encodeIfPresent(precision, forKey: .precision)
        case .selectTab(let tab):
            try c.encode("selectTab", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(tab, forKey: .tab)
        case .change(let row, let value):
            try c.encode("change", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(row, forKey: .row)
            try args.encode(value, forKey: .value)
        case .ok:
            try c.encode("ok", forKey: .action)
        case .cancel:
            try c.encode("cancel", forKey: .action)
        case .barTimestamp(let dataIndex, let point, let timestamp):
            try c.encode("barTimestamp", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(dataIndex, forKey: .dataIndex)
            try args.encode(point, forKey: .point)
            try args.encodeIfPresent(timestamp, forKey: .timestamp)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}

/// An action a host sends to the chartContentsDialog store.
public enum NenChartContentsDialogAction: Encodable, Equatable, Sendable {
    /// Opens the dialog at `tab` with an empty search, or at the first tab when `tab` is not listed.
    case open(tab: String)
    /// Closes the dialog.
    case close
    /// Selects the tab with this id.
    case selectTab(tab: String)
    /// Sets the search text; the open tab lists the rows whose name, label or description contain it, ignoring case.
    case setSearch(text: String)
    /// Presses the row, its Edit action or a footer action with this id, doing what the matching toolbar menu item does. A press that hands work to the host, such as picking a strategy, also closes the dialog.
    case press(id: String)
    /// Lists `rows` under the tab `tab`, replacing the rows and footer registered earlier for it. A tab with no rows is not listed.
    case registerTab(footer: [NenDialogAction] = [], label: String, rows: [NenContentRow], tab: String)

    /// The store these actions go to.
    public static var kind: NenStoreKind { .chartContentsDialog }

    private enum CodingKeys: String, CodingKey {
        case action, args
    }

    private enum ArgKeys: String, CodingKey {
        case tab
        case text
        case id
        case footer
        case label
        case rows
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .open(let tab):
            try c.encode("open", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(tab, forKey: .tab)
        case .close:
            try c.encode("close", forKey: .action)
        case .selectTab(let tab):
            try c.encode("selectTab", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(tab, forKey: .tab)
        case .setSearch(let text):
            try c.encode("setSearch", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(text, forKey: .text)
        case .press(let id):
            try c.encode("press", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(id, forKey: .id)
        case .registerTab(let footer, let label, let rows, let tab):
            try c.encode("registerTab", forKey: .action)
            var args = c.nestedContainer(keyedBy: ArgKeys.self, forKey: .args)
            try args.encode(footer, forKey: .footer)
            try args.encode(label, forKey: .label)
            try args.encode(rows, forKey: .rows)
            try args.encode(tab, forKey: .tab)
        }
    }

    /// The JSON text `chromeAct` takes as its action argument.
    public func json() throws -> String {
        String(decoding: try JSONEncoder().encode(self), as: UTF8.self)
    }
}
