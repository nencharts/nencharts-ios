import Foundation

/// A JSON value of any shape.
public enum NenJSON: Codable, Equatable, Sendable {
    case null
    case bool(Bool)
    case number(Double)
    case string(String)
    case array([NenJSON])
    case object([String: NenJSON])

    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() {
            self = .null
        } else if let value = try? c.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? c.decode(Double.self) {
            self = .number(value)
        } else if let value = try? c.decode(String.self) {
            self = .string(value)
        } else if let value = try? c.decode([NenJSON].self) {
            self = .array(value)
        } else {
            self = .object(try c.decode([String: NenJSON].self))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .null: try c.encodeNil()
        case .bool(let value): try c.encode(value)
        case .number(let value): try c.encode(value)
        case .string(let value): try c.encode(value)
        case .array(let value): try c.encode(value)
        case .object(let value): try c.encode(value)
        }
    }
}

/// A rectangle in viewport pixels that a menu or popover opens against; a point has zero width and height.
public struct NenAnchorRect: Codable, Equatable, Sendable {
    /// Height in pixels.
    public let height: Double
    /// Width in pixels.
    public let width: Double
    /// Left edge in pixels.
    public let x: Double
    /// Top edge in pixels.
    public let y: Double

    public init(height: Double, width: Double, x: Double, y: Double) {
        self.height = height
        self.width = width
        self.x = x
        self.y = y
    }
}

/// A button shared by every chrome piece.
public struct NenButtonModel: Codable, Equatable, Sendable {
    /// Whether the button shows a spinner and ignores presses.
    public let busy: Bool?
    /// Id of the icon to draw, or `null` for none.
    public let icon: String?
    /// Unique button id; a press sends it as the action value.
    public let id: String
    /// Text of the button, also its accessible name for the icon variant.
    public let label: String
    /// Whether the button is on or cannot be used.
    public let state: NenItemState
    /// How the button is drawn.
    public let variant: NenButtonVariant

    public init(busy: Bool? = nil, icon: String? = nil, id: String, label: String, state: NenItemState, variant: NenButtonVariant) {
        self.busy = busy
        self.icon = icon
        self.id = id
        self.label = label
        self.state = state
        self.variant = variant
    }
}

/// How a button is drawn.
public enum NenButtonVariant: String, Codable, Equatable, Sendable, CaseIterable {
    /// The main action of its group.
    case primary
    /// Any other action with a text label.
    case secondary
    /// A quiet text button with no fill or border, for routine actions.
    case plain
    /// An icon with no text label.
    case icon
    /// A destructive action.
    case danger
}

/// One configured entry of a bar or menu: a built-in item id, or an item the host adds.
public enum NenConfiguredItem: Codable, Equatable, Sendable {
    /// The id of a built-in item.
    case text(String)
    /// An item the host adds.
    case hostItem(NenHostItem)

    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let value = try? c.decode(String.self) {
            self = .text(value)
            return
        }
        if let value = try? c.decode(NenHostItem.self) {
            self = .hostItem(value)
            return
        }
        throw DecodingError.typeMismatch(NenConfiguredItem.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "no variant matches"))
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .text(let value):
            try c.encode(value)
        case .hostItem(let value):
            try c.encode(value)
        }
    }
}

/// The control of a row, one of 11 kinds, with the value it shows and the limits it draws.
public enum NenControl: Codable, Equatable, Sendable {
    /// An on and off switch.
    case `switch`(icons: NenSwitchIcons? = nil, label: String? = nil, large: Bool? = nil, value: Bool)
    /// A colour picker.
    case color(placeholder: String? = nil, value: String? = nil)
    /// A choice among options.
    case select(label: String? = nil, options: [NenSelectOption], value: NenControlValue? = nil)
    /// A number field.
    case number(max: Double? = nil, min: Double? = nil, nullable: Bool, placeholder: String? = nil, step: Double? = nil, value: Double? = nil)
    /// A slider.
    case slider(max: Double, min: Double, step: Double, value: Double)
    /// A line style picker: solid, dashed or dotted.
    case lineStyle(value: String)
    /// A text field.
    case text(value: String)
    /// A list of time-of-day ranges.
    case timeRanges(value: [[Int]])
    /// A horizontal level: a switch, a value and a colour.
    case level(color: String, value: Double, visible: Bool)
    /// A range of values with a switch.
    case intervalRange(from: Double, max: Double? = nil, min: Double? = nil, to: Double, visible: Bool)
    /// A grid of text cells.
    case table(cells: [[String]], cols: Int, rows: Int)

    private enum CodingKeys: String, CodingKey {
        case kind
        case icons
        case label
        case large
        case value
        case placeholder
        case options
        case max
        case min
        case nullable
        case step
        case color
        case visible
        case from
        case to
        case cells
        case cols
        case rows
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        switch try c.decode(String.self, forKey: .kind) {
        case "switch":
            self = .`switch`(icons: try c.decodeIfPresent(NenSwitchIcons.self, forKey: .icons), label: try c.decodeIfPresent(String.self, forKey: .label), large: try c.decodeIfPresent(Bool.self, forKey: .large), value: try c.decode(Bool.self, forKey: .value))
        case "color":
            self = .color(placeholder: try c.decodeIfPresent(String.self, forKey: .placeholder), value: try c.decodeIfPresent(String.self, forKey: .value))
        case "select":
            self = .select(label: try c.decodeIfPresent(String.self, forKey: .label), options: try c.decode([NenSelectOption].self, forKey: .options), value: try c.decodeIfPresent(NenControlValue.self, forKey: .value))
        case "number":
            self = .number(max: try c.decodeIfPresent(Double.self, forKey: .max), min: try c.decodeIfPresent(Double.self, forKey: .min), nullable: try c.decode(Bool.self, forKey: .nullable), placeholder: try c.decodeIfPresent(String.self, forKey: .placeholder), step: try c.decodeIfPresent(Double.self, forKey: .step), value: try c.decodeIfPresent(Double.self, forKey: .value))
        case "slider":
            self = .slider(max: try c.decode(Double.self, forKey: .max), min: try c.decode(Double.self, forKey: .min), step: try c.decode(Double.self, forKey: .step), value: try c.decode(Double.self, forKey: .value))
        case "lineStyle":
            self = .lineStyle(value: try c.decode(String.self, forKey: .value))
        case "text":
            self = .text(value: try c.decode(String.self, forKey: .value))
        case "timeRanges":
            self = .timeRanges(value: try c.decode([[Int]].self, forKey: .value))
        case "level":
            self = .level(color: try c.decode(String.self, forKey: .color), value: try c.decode(Double.self, forKey: .value), visible: try c.decode(Bool.self, forKey: .visible))
        case "intervalRange":
            self = .intervalRange(from: try c.decode(Double.self, forKey: .from), max: try c.decodeIfPresent(Double.self, forKey: .max), min: try c.decodeIfPresent(Double.self, forKey: .min), to: try c.decode(Double.self, forKey: .to), visible: try c.decode(Bool.self, forKey: .visible))
        case "table":
            self = .table(cells: try c.decode([[String]].self, forKey: .cells), cols: try c.decode(Int.self, forKey: .cols), rows: try c.decode(Int.self, forKey: .rows))
        default:
            throw DecodingError.dataCorruptedError(forKey: .kind, in: c, debugDescription: "unknown kind")
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .`switch`(let icons, let label, let large, let value):
            try c.encode("switch", forKey: .kind)
            try c.encodeIfPresent(icons, forKey: .icons)
            try c.encodeIfPresent(label, forKey: .label)
            try c.encodeIfPresent(large, forKey: .large)
            try c.encode(value, forKey: .value)
        case .color(let placeholder, let value):
            try c.encode("color", forKey: .kind)
            try c.encodeIfPresent(placeholder, forKey: .placeholder)
            try c.encodeIfPresent(value, forKey: .value)
        case .select(let label, let options, let value):
            try c.encode("select", forKey: .kind)
            try c.encodeIfPresent(label, forKey: .label)
            try c.encode(options, forKey: .options)
            try c.encodeIfPresent(value, forKey: .value)
        case .number(let max, let min, let nullable, let placeholder, let step, let value):
            try c.encode("number", forKey: .kind)
            try c.encodeIfPresent(max, forKey: .max)
            try c.encodeIfPresent(min, forKey: .min)
            try c.encode(nullable, forKey: .nullable)
            try c.encodeIfPresent(placeholder, forKey: .placeholder)
            try c.encodeIfPresent(step, forKey: .step)
            try c.encodeIfPresent(value, forKey: .value)
        case .slider(let max, let min, let step, let value):
            try c.encode("slider", forKey: .kind)
            try c.encode(max, forKey: .max)
            try c.encode(min, forKey: .min)
            try c.encode(step, forKey: .step)
            try c.encode(value, forKey: .value)
        case .lineStyle(let value):
            try c.encode("lineStyle", forKey: .kind)
            try c.encode(value, forKey: .value)
        case .text(let value):
            try c.encode("text", forKey: .kind)
            try c.encode(value, forKey: .value)
        case .timeRanges(let value):
            try c.encode("timeRanges", forKey: .kind)
            try c.encode(value, forKey: .value)
        case .level(let color, let value, let visible):
            try c.encode("level", forKey: .kind)
            try c.encode(color, forKey: .color)
            try c.encode(value, forKey: .value)
            try c.encode(visible, forKey: .visible)
        case .intervalRange(let from, let max, let min, let to, let visible):
            try c.encode("intervalRange", forKey: .kind)
            try c.encode(from, forKey: .from)
            try c.encodeIfPresent(max, forKey: .max)
            try c.encodeIfPresent(min, forKey: .min)
            try c.encode(to, forKey: .to)
            try c.encode(visible, forKey: .visible)
        case .table(let cells, let cols, let rows):
            try c.encode("table", forKey: .kind)
            try c.encode(cells, forKey: .cells)
            try c.encode(cols, forKey: .cols)
            try c.encode(rows, forKey: .rows)
        }
    }
}

/// A value a select option holds or a select control reads.
public enum NenControlValue: Codable, Equatable, Sendable {
    /// A text value.
    case text(String)
    /// A numeric value.
    case number(Double)
    /// A true or false value.
    case flag(Bool)

    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let value = try? c.decode(String.self) {
            self = .text(value)
            return
        }
        if let value = try? c.decode(Double.self) {
            self = .number(value)
            return
        }
        if let value = try? c.decode(Bool.self) {
            self = .flag(value)
            return
        }
        throw DecodingError.typeMismatch(NenControlValue.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "no variant matches"))
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .text(let value):
            try c.encode(value)
        case .number(let value):
            try c.encode(value)
        case .flag(let value):
            try c.encode(value)
        }
    }
}

/// One footer action of a dialog.
public struct NenDialogAction: Codable, Equatable, Sendable {
    /// Whether the action is destructive; it wins over `primary`.
    public let danger: Bool?
    /// Whether the action cannot be used.
    public let disabled: Bool?
    /// Unique action id; a press sends it as the action value.
    public let id: String
    /// Text of the action.
    public let label: String
    /// Whether this is the dialog's main action.
    public let primary: Bool?

    public init(danger: Bool? = nil, disabled: Bool? = nil, id: String, label: String, primary: Bool? = nil) {
        self.danger = danger
        self.disabled = disabled
        self.id = id
        self.label = label
        self.primary = primary
    }
}

/// A modal dialog whose body the piece fills.
public struct NenDialogModel: Codable, Equatable, Sendable {
    /// Footer actions in display order.
    public let actions: [NenDialogAction]
    /// Unique dialog id.
    public let id: String
    /// Whether the dialog shows.
    public let open: Bool
    /// Width of the dialog; `null` keeps the chrome's own dialog width.
    public let size: NenDialogSize?
    /// Id of the selected tab.
    public let tab: String?
    /// Tabs shown under the header, when the dialog has them.
    public let tabs: [NenDialogTab]?
    /// Title shown in the header.
    public let title: String

    public init(actions: [NenDialogAction], id: String, open: Bool, size: NenDialogSize? = nil, tab: String? = nil, tabs: [NenDialogTab]? = nil, title: String) {
        self.actions = actions
        self.id = id
        self.open = open
        self.size = size
        self.tab = tab
        self.tabs = tabs
        self.title = title
    }
}

/// How wide a dialog draws on desktop.
public enum NenDialogSize: String, Codable, Equatable, Sendable, CaseIterable {
    /// 480 pixels.
    case small
    /// 560 pixels.
    case form
    /// 720 pixels.
    case large
}

/// One tab of a dialog.
public struct NenDialogTab: Codable, Equatable, Sendable {
    /// Unique tab id; a press sends `{ tab: id }` as the action value.
    public let id: String
    /// Text of the tab.
    public let label: String

    public init(id: String, label: String) {
        self.id = id
        self.label = label
    }
}

/// An item a host adds to a toolbar, bar or menu; pressing it raises the `itemPress` event for the host to run.
public struct NenHostItem: Codable, Equatable, Sendable {
    /// Id of the icon to draw, or `null` for none.
    public let icon: String?
    /// Unique item id, sent back in the `itemPress` event.
    public let id: String
    /// Text of the item.
    public let label: String

    public init(icon: String? = nil, id: String, label: String) {
        self.icon = icon
        self.id = id
        self.label = label
    }
}

/// One entry of a toolbar, bar or menu.
public struct NenItem: Codable, Equatable, Sendable {
    /// Id of the icon to draw, or `null` for none.
    public let icon: String?
    /// Unique item id.
    public let id: String
    /// How the item behaves.
    public let kind: NenItemKind
    /// Text of the item.
    public let label: String
    /// The state the item is drawn in.
    public let state: NenItemState

    public init(icon: String? = nil, id: String, kind: NenItemKind, label: String, state: NenItemState) {
        self.icon = icon
        self.id = id
        self.kind = kind
        self.label = label
        self.state = state
    }
}

/// How an item of a toolbar or menu behaves.
public enum NenItemKind: String, Codable, Equatable, Sendable, CaseIterable {
    /// A button that runs an action.
    case button
    /// A button that opens a menu of further items.
    case menu
    /// A row of choices shown side by side.
    case chips
    /// The symbol shown with its picker.
    case symbol
    /// A line between groups of items.
    case divider
    /// Empty space that pushes the items after it to the far end.
    case spacer
}

/// The state an item is drawn in.
public struct NenItemState: Codable, Equatable, Sendable {
    /// Whether the item is switched on or open.
    public let active: Bool
    /// Whether the item is drawn but cannot be used.
    public let disabled: Bool

    public init(active: Bool, disabled: Bool) {
        self.active = active
        self.disabled = disabled
    }
}

/// A menu of items opened from a button, a toolbar or a press on the chart.
public struct NenMenuModel: Codable, Equatable, Sendable {
    /// Where the menu opens.
    public let anchor: NenAnchorRect?
    /// Unique menu id.
    public let id: String
    /// Items in display order; choosing one sends its id as the action value.
    public let items: [NenItem]
    /// Whether the menu shows.
    public let open: Bool
    /// Which side of the anchor it opens on.
    public let placement: NenMenuPlacement?

    public init(anchor: NenAnchorRect? = nil, id: String, items: [NenItem], open: Bool, placement: NenMenuPlacement? = nil) {
        self.anchor = anchor
        self.id = id
        self.items = items
        self.open = open
        self.placement = placement
    }
}

/// Which side of its anchor a menu or popover opens on.
public enum NenMenuPlacement: String, Codable, Equatable, Sendable, CaseIterable {
    /// Under the anchor.
    case below
    /// To the right of the anchor.
    case right
}

/// A floating panel whose content the piece fills.
public struct NenPopoverModel: Codable, Equatable, Sendable {
    /// Where the popover opens.
    public let anchor: NenAnchorRect?
    /// Unique popover id.
    public let id: String
    /// Whether the popover shows.
    public let open: Bool
    /// Which side of the anchor it opens on.
    public let placement: NenMenuPlacement?

    public init(anchor: NenAnchorRect? = nil, id: String, open: Bool, placement: NenMenuPlacement? = nil) {
        self.anchor = anchor
        self.id = id
        self.open = open
        self.placement = placement
    }
}

/// One row of a model: a label and a control.
public struct NenRow: Codable, Equatable, Sendable {
    /// The control, with its value.
    public let control: NenControl
    /// Whether the control is drawn but cannot be changed.
    public let disabled: Bool
    /// Unique row id.
    public let id: String
    /// Text shown beside the control.
    public let label: String
    /// Whether the row shows.
    public let visible: Bool

    public init(control: NenControl, disabled: Bool, id: String, label: String, visible: Bool) {
        self.control = control
        self.disabled = disabled
        self.id = id
        self.label = label
        self.visible = visible
    }
}

/// A titled group of rows.
public struct NenSection: Codable, Equatable, Sendable {
    /// Unique section id.
    public let id: String
    /// Rows of the section.
    public let rows: [NenRow]
    /// Section title.
    public let title: String

    public init(id: String, rows: [NenRow], title: String) {
        self.id = id
        self.rows = rows
        self.title = title
    }
}

/// One choice of a select control.
public struct NenSelectOption: Codable, Equatable, Sendable {
    /// Text shown for the choice.
    public let label: String
    /// Value written when the choice is picked.
    public let value: NenControlValue?

    public init(label: String, value: NenControlValue? = nil) {
        self.label = label
        self.value = value
    }
}

/// The icons a switch shows inside its thumb.
public struct NenSwitchIcons: Codable, Equatable, Sendable {
    /// Icon name shown while the switch is off.
    public let off: String
    /// Icon name shown while the switch is on.
    public let on: String

    public init(off: String, on: String) {
        self.off = off
        self.on = on
    }
}
