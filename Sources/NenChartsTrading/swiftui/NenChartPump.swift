import Combine
import Foundation

/// An event the chart emitted under `name`, with its JSON payload.
public struct NenChartEvent {
    public let name: String
    public let payloadJson: String
}

/// An error the chart reported to its host.
public struct NenChartFailure {
    public let source: String
    public let command: String
    public let message: String
    public let code: String?
}

/// Holds the state the chart controller reports. The model feeds it every event that `takeEvents` returns, on the main thread.
public final class NenChartPump: ObservableObject, @unchecked Sendable {
    private static let kindKey = "kind"
    private static let symbolKey = "symbol"
    private static let documentKey = "document"
    private static let nameKey = "name"
    private static let snapshotsKey = "snapshots"
    private static let settingsLoadKind = "persistenceSettingsLoad"
    private static let settingsLoadedCommand = "persistenceSettingsLoaded"
    private static let drawingsLoadKind = "persistenceLoad"
    private static let drawingsLoadedCommand = "persistenceLoaded"
    private static let drawingsSaveKind = "persistenceSave"

    private let answerCommand: (String, String) -> Void
    private let drawings: NenDrawingsPersistence
    private var drawingsQueue: Task<Void, Never>?
    var wakeTask: Task<Void, Never>?

    /// The controller state, one JSON value per top-level key, patched by each change.
    @Published public private(set) var state: [String: Any] = [:]
    /// The revision of each chrome store kind that has changed.
    @Published public private(set) var chromeRevisions: [String: UInt64] = [:]
    /// The latest error the chart reported, or nil.
    @Published public private(set) var lastFailure: NenChartFailure?
    /// True once the chart has reported its first state.
    @Published public private(set) var isReady = false
    /// True once the chart was destroyed.
    @Published public private(set) var isDestroyed = false

    /// Chart events, sent only for names the host listened to.
    public let events = PassthroughSubject<NenChartEvent, Never>()

    init(drawings: NenDrawingsPersistence, answerCommand: @escaping (String, String) -> Void) {
        self.drawings = drawings
        self.answerCommand = answerCommand
    }

    deinit {
        wakeTask?.cancel()
    }

    func apply(event: HostEvent) {
        switch event {
        case let .stateChanged(changesJson):
            state.merge(Self.object(of: changesJson)) { _, changed in changed }
        case let .chromeChanged(revisionsJson):
            for (kind, revision) in Self.object(of: revisionsJson) {
                chromeRevisions[kind] = (revision as? NSNumber)?.uint64Value
            }
        case let .emit(name, payloadJson):
            events.send(NenChartEvent(name: name, payloadJson: payloadJson))
        case let .error(source, command, message, code):
            lastFailure = NenChartFailure(source: source, command: command, message: message, code: code)
        case .ready:
            isReady = true
        case .destroyed:
            isDestroyed = true
        case let .request(requestJson):
            answer(request: Self.object(of: requestJson))
        default:
            break
        }
    }

    private func answer(request: [String: Any]) {
        switch request[Self.kindKey] as? String {
        case Self.settingsLoadKind:
            send(Self.settingsLoadedCommand, [Self.documentKey: NSNull()])
        case Self.drawingsLoadKind:
            loadDrawings(key: request[Self.symbolKey] as? String ?? "")
        case Self.drawingsSaveKind:
            saveDrawings(key: request[Self.symbolKey] as? String ?? "", snapshots: Self.snapshots(of: request))
        case NenChartTimezone.rulesKind:
            let reply = NenChartTimezone.answer(of: request)
            send(reply.command, reply.args)
        default:
            break
        }
    }

    private func loadDrawings(key: String) {
        enqueueDrawingsWork { [self] in
            let stored = (try? await drawings.load(key: key)) ?? []
            let reply = Self.drawingsLoadedReply(key: key, stored: stored)
            send(reply.command, reply.args)
        }
    }

    static func drawingsLoadedReply(key: String, stored: [NenJSON]) -> (command: String, args: [String: Any]) {
        let snapshots = (try? JSONSerialization.jsonObject(with: JSONEncoder().encode(stored))) ?? [Any]()
        return (drawingsLoadedCommand, [nameKey: key, snapshotsKey: snapshots])
    }

    private func saveDrawings(key: String, snapshots: [NenJSON]) {
        enqueueDrawingsWork { [drawings] in
            try? await drawings.save(key: key, snapshots: snapshots)
        }
    }

    private func enqueueDrawingsWork(_ work: @escaping @MainActor @Sendable () async -> Void) {
        let previous = drawingsQueue
        drawingsQueue = Task { @MainActor in
            await previous?.value
            await work()
        }
    }

    static func snapshots(of request: [String: Any]) -> [NenJSON] {
        guard let raw = request[snapshotsKey],
              let data = try? JSONSerialization.data(withJSONObject: raw)
        else { return [] }
        return (try? JSONDecoder().decode([NenJSON].self, from: data)) ?? []
    }

    private func send(_ command: String, _ args: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: args) else { return }
        answerCommand(command, String(decoding: data, as: UTF8.self))
    }

    static func object(of json: String) -> [String: Any] {
        guard let data = json.data(using: .utf8),
              let parsed = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return [:] }
        return parsed
    }
}
