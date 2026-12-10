import Foundation

/// Where the chart settings and their templates are saved. Every method may throw; the host shows a template failure in the chart settings dialog.
public protocol NenSettingsPersistence: AnyObject, Sendable {
    /// Saves the settings document the dialog kept when OK was pressed.
    func save(document: NenJSON) async throws
    /// Lists the saved templates.
    func templates() async throws -> [NenSettingsTemplate]
    /// Saves a template; a template with the same name is replaced.
    func saveTemplate(name: String, document: NenJSON) async throws
    /// Deletes the template called `name`.
    func deleteTemplate(name: String) async throws
}

/// Keeps the settings in memory for the life of the process. It is the default persistence of `NenProHost`.
public actor NenMemorySettings: NenSettingsPersistence {
    private var saved: NenJSON?
    private var held: [NenSettingsTemplate] = []

    public init() {}

    /// The settings document saved last, or nil before the first save.
    public var savedDocument: NenJSON? { saved }

    public func save(document: NenJSON) {
        saved = document
    }

    public func templates() -> [NenSettingsTemplate] {
        held
    }

    public func saveTemplate(name: String, document: NenJSON) {
        let template = NenSettingsTemplate(document: document, name: name)
        if let index = held.firstIndex(where: { $0.name == name }) {
            held[index] = template
        } else {
            held.append(template)
        }
    }

    public func deleteTemplate(name: String) {
        held.removeAll { $0.name == name }
    }
}
