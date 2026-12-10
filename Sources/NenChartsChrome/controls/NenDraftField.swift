import SwiftUI
import UIKit

struct NenDraftField: View {
    let spec: NenSpec
    let part: String
    let shown: String
    var placeholder = ""
    var keyboard: UIKeyboardType = .default
    var isFlexible = false
    var label: String?
    let identifier: String
    let commit: (String) -> String

    private enum Constant {
        static let flexibleMinWidth = "field-width-number"
    }

    @Environment(\.isEnabled) private var isEnabled
    @FocusState private var isFocused: Bool
    @State private var draft: String
    @State private var isDirty = false

    init(
        spec: NenSpec,
        part: String,
        shown: String,
        placeholder: String = "",
        keyboard: UIKeyboardType = .default,
        isFlexible: Bool = false,
        label: String? = nil,
        identifier: String,
        commit: @escaping (String) -> String
    ) {
        self.spec = spec
        self.part = part
        self.shown = shown
        self.placeholder = placeholder
        self.keyboard = keyboard
        self.isFlexible = isFlexible
        self.label = label
        self.identifier = identifier
        self.commit = commit
        _draft = State(initialValue: shown)
    }

    var body: some View {
        TextField(placeholder, text: draftBinding)
            .focused($isFocused)
            .keyboardType(keyboard)
            .textInputAutocapitalization(.never)
            .disableAutocorrection(true)
            .monospacedDigit()
            .onSubmit(finish)
            .onChange(of: isFocused) { focused in
                if !focused { finish() }
            }
            .onChange(of: shown) { next in
                if !isDirty { draft = next }
            }
            .nenSurface(fieldStyle)
            .frame(maxWidth: isFlexible ? .infinity : nil)
            .accessibilityLabel(label ?? placeholder)
            .nenIdentifier(identifier)
    }

    private var fieldStyle: NenResolvedStyle {
        var style = spec.style(part, focused: isFocused, enabled: isEnabled)
        if isFlexible { style.minWidth = spec.size(Constant.flexibleMinWidth) }
        return style
    }

    private var draftBinding: Binding<String> {
        Binding(
            get: { draft },
            set: { next in
                draft = next
                isDirty = true
            }
        )
    }

    private func finish() {
        guard isDirty else { return }
        isDirty = false
        draft = commit(draft)
    }
}
