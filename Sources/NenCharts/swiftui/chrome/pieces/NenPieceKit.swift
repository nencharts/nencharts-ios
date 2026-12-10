import SwiftUI

protocol NenStoreAction: Encodable {
    static var kind: NenStoreKind { get }
    func json() throws -> String
}

extension NenToolbarAction: NenStoreAction {}
extension NenSymbolPickerAction: NenStoreAction {}
extension NenScrollButtonAction: NenStoreAction {}
extension NenNoteEditorAction: NenStoreAction {}
extension NenDrawingBarAction: NenStoreAction {}
extension NenDrawingToolbarAction: NenStoreAction {}
extension NenContextMenuAction: NenStoreAction {}
extension NenCrosshairMenuAction: NenStoreAction {}
extension NenChartSettingsAction: NenStoreAction {}
extension NenChartContentsDialogAction: NenStoreAction {}
extension NenDrawingSettingsAction: NenStoreAction {}

extension NenChromeStore {
    func send(_ action: some NenStoreAction) {
        guard let json = try? action.json() else { return }
        act(json)
    }
}

enum NenFrameId {
    static let chart = "chart"
    static let layout = "layout"
}

struct NenFrameKey: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]

    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue()) { _, latest in latest }
    }
}

extension View {
    func nenReportFrame(_ id: String) -> some View {
        background(
            GeometryReader { proxy in
                Color.clear.preference(key: NenFrameKey.self, value: [id: proxy.frame(in: .global)])
            }
        )
    }
}

extension CGRect {
    var nenAnchor: NenAnchorRect {
        NenAnchorRect(height: height, width: width, x: minX, y: minY)
    }
}

@MainActor
struct NenStoreView<Model: Decodable, Content: View>: View {
    @StateObject private var store: NenChromeStore<Model>
    private let content: (Model, NenChromeStore<Model>) -> Content

    init(chart: NenChartModel, kind: NenStoreKind, @ViewBuilder content: @escaping (Model, NenChromeStore<Model>) -> Content) {
        _store = StateObject(wrappedValue: NenChromeStore<Model>(chart: chart, kind: kind.rawValue))
        self.content = content
    }

    var body: some View {
        if let model = store.model {
            content(model, store)
        }
    }
}

struct NenSlotView: View {
    let name: String
    @Environment(\.nenSlots) private var slots

    var body: some View {
        if let build = slots[name] {
            build()
        }
    }
}

enum NenButtons {
    static let idleState = NenItemState(active: false, disabled: false)

    static func model(id: String, label: String, icon: String? = nil, variant: NenButtonVariant, state: NenItemState = idleState) -> NenButtonModel {
        NenButtonModel(busy: nil, icon: icon, id: id, label: label, state: state, variant: variant)
    }

    static func model(of item: NenItem, variant: NenButtonVariant) -> NenButtonModel {
        model(id: item.id, label: item.label, icon: item.icon, variant: variant, state: item.state)
    }

    static func iconOrText(_ item: NenItem) -> NenButtonVariant {
        item.icon == nil ? .secondary : .icon
    }
}

struct NenFieldStyle: ViewModifier {
    let theme: NenTheme

    func body(content: Content) -> some View {
        content
            .font(.system(size: theme.size(NenTokenName.fontSizeLarge)))
            .foregroundColor(theme.color(NenTokenName.objectPrimary))
            .padding(.horizontal, theme.size(NenTokenName.paddingX))
            .frame(minHeight: theme.size(NenTokenName.fieldHeight))
            .background(theme.color(NenTokenName.backgroundField))
            .clipShape(RoundedRectangle(cornerRadius: theme.size(NenTokenName.radiusSmall)))
            .overlay(
                RoundedRectangle(cornerRadius: theme.size(NenTokenName.radiusSmall))
                    .stroke(theme.color(NenTokenName.border), lineWidth: theme.size(NenTokenName.borderWidth))
            )
    }
}

extension View {
    func nenField(_ theme: NenTheme) -> some View {
        modifier(NenFieldStyle(theme: theme))
    }
}
