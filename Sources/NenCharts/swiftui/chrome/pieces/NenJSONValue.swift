import Foundation

extension NenJSON {
    /// Wraps the value a control sends: a `NenJSON`, `Bool`, number, `String`, `NSNull`, array or dictionary of those.
    init(any value: Any) {
        switch value {
        case let json as NenJSON:
            self = json
        case let text as String:
            self = .string(text)
        case let number as NSNumber:
            self = CFGetTypeID(number) == CFBooleanGetTypeID() ? .bool(number.boolValue) : .number(number.doubleValue)
        case let list as [Any]:
            self = .array(list.map { NenJSON(any: $0) })
        case let fields as [String: Any]:
            self = .object(fields.mapValues { NenJSON(any: $0) })
        default:
            self = .null
        }
    }
}
