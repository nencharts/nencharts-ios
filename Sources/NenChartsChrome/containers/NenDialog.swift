import SwiftUI

/// Draws a dialog for `model` around `content`.
///
/// `act` receives the id of a footer action as a `String`, `["tab": id]` when a tab is picked, and `false` when the dialog is dismissed.
public struct NenDialog: View {
    public let model: Any
    public let act: (Any) -> Void
    private let content: AnyView

    public init(model: Any, act: @escaping (Any) -> Void) {
        self.model = model
        self.act = act
        self.content = AnyView(EmptyView())
    }

    public init<Content: View>(model: NenDialogModel, act: @escaping (Any) -> Void, @ViewBuilder content: () -> Content) {
        self.model = model
        self.act = act
        self.content = AnyView(content())
    }

    public var body: some View {
        if let dialog = model as? NenDialogModel {
            NenOverridable(\.dialog, model: dialog, act: act) {
                NenDialogContent(model: dialog, act: act, content: content)
            }
        }
    }
}

private struct NenDialogContent: View {
    let model: NenDialogModel
    let act: (Any) -> Void
    let content: AnyView

    @Environment(\.nenTheme) private var theme

    private enum Constant {
        static let dismiss = false
        static let tabKey = "tab"
        static let closeIcon = "close"
        static let closeLabel = "Close dialog"
        static let containerPrefix = "container-"
        static let marginSides: CGFloat = 2
        static let leadingActionThreshold = 3
    }

    private var spec: NenSpec { NenSpec(kind: "dialog", theme: theme) }

    var body: some View {
        if model.open {
            GeometryReader { screen in
                ZStack {
                    (spec.style("scrim").background ?? Color.clear)
                        .ignoresSafeArea()
                        .contentShape(Rectangle())
                        .onTapGesture { act(Constant.dismiss) }
                    container(in: screen.size)
                }
                .frame(width: screen.size.width, height: screen.size.height)
            }
        }
    }

    private func container(in screen: CGSize) -> some View {
        var style = spec.style("container")
        let margin = spec.size("gap-large") * Constant.marginSides
        let sized = model.size.flatMap { spec.style(Constant.containerPrefix + $0.rawValue).width }
        let width = Swift.min(sized ?? style.width ?? screen.width, screen.width - margin)
        let height = Swift.min(spec.size("dialog-max-height"), screen.height - margin)
        style.width = nil
        return VStack(spacing: 0) {
            header
            if let tabs = model.tabs, !tabs.isEmpty {
                tabRow(tabs)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: spec.style("body").gap) {
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .nenSurface(spec.style("body"))
            }
            footer
        }
        .frame(width: width)
        .frame(maxHeight: height)
        .fixedSize(horizontal: false, vertical: true)
        .clipShape(RoundedRectangle(cornerRadius: style.radius))
        .nenSurface(style)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(model.title)
        .accessibilityAddTraits(.isModal)
        .nenIdentifier("dialog")
    }

    private var header: some View {
        HStack(spacing: 0) {
            Text(model.title)
                .fontWeight(.semibold)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            Button {
                act(Constant.dismiss)
            } label: {
                NenIcon(Constant.closeIcon, size: spec.size("icon-size"))
            }
            .buttonStyle(NenPressStyle(spec: spec, part: "close"))
            .accessibilityLabel(Constant.closeLabel)
            .nenIdentifier("dialog.close")
        }
        .nenSurface(spec.style("header"))
    }

    private func tabRow(_ tabs: [NenDialogTab]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: spec.style("tabs").gap) {
                ForEach(tabs, id: \.id) { tab in
                    Button {
                        act([Constant.tabKey: tab.id])
                    } label: {
                        Text(tab.label)
                    }
                    .buttonStyle(NenPressStyle(spec: spec, part: "tab", selected: tab.id == model.tab))
                    .accessibilityAddTraits(tab.id == model.tab ? .isSelected : [])
                    .nenIdentifier("dialog.tab." + tab.id)
                }
            }
            .nenSurface(spec.style("tabs"))
        }
    }

    private var footer: some View {
        let actions = model.actions
        let leadsAlone = actions.count >= Constant.leadingActionThreshold
        return HStack(spacing: spec.style("footer").gap) {
            if leadsAlone, let first = actions.first {
                actionButton(first)
            }
            Spacer(minLength: 0)
            ForEach(leadsAlone ? Array(actions.dropFirst()) : actions, id: \.id) { action in
                actionButton(action)
            }
        }
        .nenSurface(spec.style("footer"))
    }

    private func variant(of action: NenDialogAction) -> NenButtonVariant {
        if action.danger == true { return .danger }
        return action.primary == true ? .primary : .secondary
    }

    private func actionButton(_ action: NenDialogAction) -> some View {
        let button = NenButtonModel(
            id: action.id,
            label: action.label,
            state: NenItemState(active: false, disabled: action.disabled == true),
            variant: variant(of: action)
        )
        return NenButtonContent(model: button) { act($0) }
    }
}
