import Foundation

/// Where the drawings of a chart are saved, one list per key. The key is the chart's symbol. Every method may throw; a failed load starts the chart with no drawings.
public protocol NenDrawingsPersistence: AnyObject, Sendable {
    /// The drawings saved under `key`, empty when there are none.
    func load(key: String) async throws -> [NenJSON]
    /// Replaces the drawings saved under `key` with `snapshots`.
    func save(key: String, snapshots: [NenJSON]) async throws
}

/// Keeps the drawings in memory for the life of the process. It is the default persistence of `NenChartModel`.
public actor NenMemoryDrawings: NenDrawingsPersistence {
    private var drawings: [String: [NenJSON]] = [:]

    public init() {}

    public func load(key: String) -> [NenJSON] {
        drawings[key] ?? []
    }

    public func save(key: String, snapshots: [NenJSON]) {
        drawings[key] = snapshots
    }
}
