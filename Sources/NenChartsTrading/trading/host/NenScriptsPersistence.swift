import Foundation

/// Where the custom Pine strategies and indicators are saved. Every method may throw; the host shows a failed save in the script editor.
public protocol NenScriptsPersistence: AnyObject, Sendable {
    /// Lists the saved scripts of `kind`.
    func scripts(kind: NenScriptKind) async throws -> [NenScript]
    /// Replaces the saved scripts of `kind` with `scripts`.
    func save(kind: NenScriptKind, scripts: [NenScript]) async throws
}

/// Keeps the scripts in memory for the life of the process. It is the default persistence of `NenTradingChartHost`.
public actor NenMemoryScripts: NenScriptsPersistence {
    private var held: [NenScriptKind: [NenScript]] = [:]

    public init() {}

    public func scripts(kind: NenScriptKind) -> [NenScript] {
        held[kind] ?? []
    }

    public func save(kind: NenScriptKind, scripts: [NenScript]) {
        held[kind] = scripts
    }
}
