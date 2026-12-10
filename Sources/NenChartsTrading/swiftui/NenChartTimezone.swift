import Foundation

enum NenChartTimezone {
    private static let requestIdKey = "requestId"
    private static let nameKey = "name"
    private static let fromKey = "from"
    private static let toKey = "to"
    private static let transitionsKey = "transitions"
    private static let millisecondsPerSecond: Int64 = 1000
    private static let minuteMs: Int64 = 60_000
    private static let weekMinutes: Int64 = 7 * 24 * 60
    private static let maxDateMs: Int64 = 8_640_000_000_000_000
    static let rulesKind = "timezoneRules"
    static let rulesCommand = "setTimezoneRules"
    static let failCommand = "failTimezoneRules"

    static func answer(of request: [String: Any]) -> (command: String, args: [String: Any]) {
        let requestId = request[requestIdKey] ?? NSNull()
        let failure = (failCommand, [requestIdKey: requestId])
        guard let from = (request[fromKey] as? NSNumber)?.int64Value,
              let to = (request[toKey] as? NSNumber)?.int64Value,
              from <= to,
              from >= -maxDateMs,
              to <= maxDateMs,
              let zone = zone(named: request[nameKey] as? String)
        else { return failure }
        let args: [String: Any] = [
            requestIdKey: requestId,
            fromKey: request[fromKey] ?? NSNull(),
            toKey: request[toKey] ?? NSNull(),
            transitionsKey: transitions(of: zone, from: from, to: to),
        ]
        return (rulesCommand, args)
    }

    private static func zone(named name: String?) -> TimeZone? {
        guard let name, !name.isEmpty else { return TimeZone.current }
        return TimeZone(identifier: name)
    }

    private static func offsetMs(of zone: TimeZone, at ms: Int64) -> Int64 {
        let seconds = Double(ms.floorDivided(by: millisecondsPerSecond))
        return Int64(zone.secondsFromGMT(for: Date(timeIntervalSince1970: seconds))) * millisecondsPerSecond
    }

    private static func transitions(of zone: TimeZone, from: Int64, to: Int64) -> [Int64] {
        let minutes = (to - from + minuteMs - 1) / minuteMs
        let weeks = (minutes + weekMinutes - 1) / weekMinutes
        func at(_ minute: Int64) -> Int64 { min(from + minute * minuteMs, to) }

        var held = offsetMs(of: zone, at: from)
        var out = [from, held]
        for week in 0 ..< weeks {
            let end = min((week + 1) * weekMinutes, minutes)
            let reached = offsetMs(of: zone, at: at(end))
            var lo = week * weekMinutes
            while lo < end && reached != held {
                var hi = end
                while hi - lo > 1 {
                    let mid = lo + (hi - lo) / 2
                    if offsetMs(of: zone, at: at(mid)) == held { lo = mid } else { hi = mid }
                }
                held = offsetMs(of: zone, at: at(hi))
                lo = hi
                out.append(at(hi))
                out.append(held)
            }
        }
        return out
    }
}

private extension Int64 {
    func floorDivided(by divisor: Int64) -> Int64 {
        let quotient = self / divisor
        return self % divisor < 0 ? quotient - 1 : quotient
    }
}
