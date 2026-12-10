import Combine
import Foundation
import UIKit

/// Owns one chart for a `NenChart` view. The chart lives as long as the model does, because the chart registry keeps only weak references.
@MainActor
public final class NenChartModel: ObservableObject {
    private static let fontNameKey = "name"
    private static let fontFaceKey = "face"

    private nonisolated static let millisecondsPerSecond = 1000.0
    private nonisolated static let emptyJson = "{}"
    private nonisolated static let destroyMethod = "destroy"
    private nonisolated static let legendStreamMethod = "setLegendStream"
    private nonisolated static let legendChangeEvent = "legendChange"
    private nonisolated static let legendStreamOnKey = "on"
    private nonisolated static let reduceMotionKey = "reduceMotion"

    private let handle: ChartHandle
    private let controller: ChartController
    private var pumpChange: AnyCancellable?
    private var reduceMotionChange: AnyCancellable?
    private let baseOptionsJson: String?

    /// Receives the controller events: its `state`, `events` and `lastFailure` update as the chart changes.
    public let pump: NenChartPump

    /// The id of the chart, as a decimal string.
    public var chartId: String {
        String(handle.id())
    }

    /// Creates a chart from its JSON create arguments and installs the font for `fontFamily`.
    ///
    /// - Parameters:
    ///   - argsJson: The JSON create arguments of the chart.
    ///   - fontFamily: A font family or PostScript name, or `"system"`. The default, nil, uses the bundled Inter Regular.
    ///   - optionsJson: The JSON host options of the controller.
    ///   - platformStylesJson: The JSON styles the option styles merge over.
    ///   - isDeferred: True to start the chart when the first view is retained instead of at once.
    ///   - drawings: Where the chart saves its drawings, keyed by symbol. The default keeps them in memory.
    /// - Throws: `ChartError` when the arguments are invalid or the chart cannot be created.
    public init(
        argsJson: String,
        fontFamily: String? = nil,
        optionsJson: String? = nil,
        platformStylesJson: String? = nil,
        isDeferred: Bool = false,
        drawings: NenDrawingsPersistence = NenMemoryDrawings()
    ) throws {
        let handle = try ChartHandle.create(argsJson: argsJson)
        self.handle = handle
        self.baseOptionsJson = optionsJson
        let face = NenChartFonts.bytes(family: fontFamily)
        if !face.isEmpty {
            let args = fontFamily.map { [Self.fontNameKey: $0] } ?? [:]
            let argsData = try JSONSerialization.data(withJSONObject: args)
            _ = try handle.command(name: "setFont", argsJson: String(decoding: argsData, as: UTF8.self), bytes: face)
        }
        for (name, bytes) in NenChartFonts.bundledFaces(family: fontFamily) {
            let argsData = try JSONSerialization.data(withJSONObject: [Self.fontFaceKey: name])
            _ = try handle.command(name: "setFont", argsJson: String(decoding: argsData, as: UTF8.self), bytes: bytes)
        }
        let nowMs = Self.nowMs()
        let controller = try ChartController(
            chart: handle,
            optionsJson: Self.optionsJson(base: optionsJson, isReduceMotion: UIAccessibility.isReduceMotionEnabled),
            platformStylesJson: platformStylesJson ?? Self.emptyJson,
            drawingIdSeed: UUID().uuidString,
            isDeferred: isDeferred,
            nowMs: nowMs
        )
        let pump = NenChartPump(drawings: drawings) { name, argsJson in
            _ = try? handle.command(name: name, argsJson: argsJson, bytes: nil)
        }
        try controller.ownCommits()
        try controller.start(nowMs: nowMs)
        pump.wakeTask = Task { @MainActor [weak pump] in
            while !Task.isCancelled {
                do {
                    try await controller.nextWake()
                } catch {
                    break
                }
                for event in controller.takeEvents() {
                    pump?.apply(event: event)
                }
            }
        }
        self.controller = controller
        self.pump = pump
        pumpChange = pump.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
        reduceMotionChange = NotificationCenter.default
            .publisher(for: UIAccessibility.reduceMotionStatusDidChangeNotification)
            .sink { [weak self] _ in
                self?.applyReduceMotion()
            }
    }

    deinit {
        pump.wakeTask?.cancel()
        _ = try? controller.call(method: Self.destroyMethod, argsJson: Self.emptyJson, nowMs: Self.nowMs())
    }

    /// Runs the chart method `method` and returns its settled JSON value. A method that completes at once answers at once.
    ///
    /// - Parameters:
    ///   - method: The chart handle method name.
    ///   - argsJson: A JSON object of the arguments, keyed by parameter name.
    /// - Throws: `ChartError` when the call is rejected or fails.
    public func call(_ method: String, argsJson: String? = nil) async throws -> String {
        try await controller.callAsync(method: method, argsJson: argsJson ?? Self.emptyJson, nowMs: Self.nowMs())
    }

    private nonisolated static func optionsJson(base: String?, isReduceMotion: Bool) -> String {
        let data = Data((base ?? emptyJson).utf8)
        guard var options = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
            return base ?? emptyJson
        }
        options[reduceMotionKey] = isReduceMotion
        let merged = try? JSONSerialization.data(withJSONObject: options)
        return merged.map { String(decoding: $0, as: UTF8.self) } ?? base ?? emptyJson
    }

    private func applyReduceMotion() {
        let json = Self.optionsJson(base: baseOptionsJson, isReduceMotion: UIAccessibility.isReduceMotionEnabled)
        try? controller.updateOptions(optionsJson: json, nowMs: Self.nowMs())
    }

    func setPresetStyles(_ presetStylesJson: String) throws {
        try controller.setPresetStyles(presetStylesJson: presetStylesJson, nowMs: Self.nowMs())
    }

    /// Starts delivering the chart event `name` to `pump.events`.
    public func listen(_ name: String) {
        controller.listen(name: name)
    }

    /// Stops one `listen` of the chart event `name`.
    public func unlisten(_ name: String) {
        controller.unlisten(name: name)
    }

    /// The model of the chrome store `kind` as JSON, for example `toolbar`.
    ///
    /// - Throws: `ChartError` when `kind` is not a store kind or the read fails.
    public func chromeRead(kind: String) throws -> String {
        try controller.chromeRead(kind: kind)
    }

    /// Sends the JSON action `actionJson` to the chrome store `kind`.
    ///
    /// - Throws: `ChartError` when `kind` is not a store kind or the store rejects the action.
    public func chromeAct(kind: String, actionJson: String) throws {
        try controller.chromeAct(kind: kind, actionJson: actionJson)
    }

    /// The revision of the chrome store `kind`; it changes whenever the store's model does.
    ///
    /// - Throws: `ChartError` when `kind` is not a store kind.
    public func chromeRevision(kind: String) throws -> UInt64 {
        try controller.chromeRevision(kind: kind)
    }

    /// Turns the legend stream on or off. While it is on, each legend change reaches `pump.events` under the name `legendChange`. Pair every call with `isOn: true` with one with `isOn: false`.
    ///
    /// - Throws: `ChartError` when the chart rejects the command.
    public func setLegendStream(isOn: Bool) throws {
        let argsData = try JSONSerialization.data(withJSONObject: [Self.legendStreamOnKey: isOn])
        _ = try handle.command(name: Self.legendStreamMethod, argsJson: String(decoding: argsData, as: UTF8.self), bytes: nil)
        if isOn {
            listen(Self.legendChangeEvent)
        } else {
            unlisten(Self.legendChangeEvent)
        }
    }

    private nonisolated static func nowMs() -> Double {
        ProcessInfo.processInfo.systemUptime * millisecondsPerSecond
    }
}
