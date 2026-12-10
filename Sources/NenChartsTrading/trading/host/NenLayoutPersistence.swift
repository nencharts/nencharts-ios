import Foundation

/// Where the layout document is saved. Every method may throw; a failed load starts the layout empty.
public protocol NenLayoutPersistence: AnyObject, Sendable {
    /// The saved layout document, or nil when none is saved.
    func loadLayout() async throws -> NenJSON?
    /// Replaces the saved layout document with `document`.
    func saveLayout(document: NenJSON) async throws
}

/// Keeps the layout document in memory for the life of the process. It is the default persistence of `NenTradingHost`.
public actor NenMemoryLayout: NenLayoutPersistence {
    private var saved: NenJSON?

    public init() {}

    public func loadLayout() -> NenJSON? {
        saved
    }

    public func saveLayout(document: NenJSON) {
        saved = document
    }
}
