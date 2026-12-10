import Combine
import Foundation

/// Holds the decoded model of one chrome store and reads it again only when that store's revision changes.
@MainActor
public final class NenChromeStore<Model: Decodable>: ObservableObject {
    private let chart: NenChartModel
    private let kind: String
    private var revisionChange: AnyCancellable?

    /// The latest model of the store, or nil until a read succeeds.
    @Published public private(set) var model: Model?

    /// Reads the store `kind` once, then follows its revision.
    ///
    /// - Parameters:
    ///   - chart: The chart that owns the store.
    ///   - kind: The store kind name, for example `toolbar`.
    public init(chart: NenChartModel, kind: String) {
        self.chart = chart
        self.kind = kind
        read()
        revisionChange = chart.pump.$chromeRevisions
            .map { $0[kind] }
            .removeDuplicates()
            .dropFirst()
            .sink { [weak self] _ in
                self?.read()
            }
    }

    /// Sends the JSON action `actionJson` to the store.
    public func act(_ actionJson: String) {
        try? chart.chromeAct(kind: kind, actionJson: actionJson)
    }

    private func read() {
        guard let json = try? chart.chromeRead(kind: kind),
              let decoded = try? JSONDecoder().decode(Model.self, from: Data(json.utf8))
        else { return }
        model = decoded
    }
}
