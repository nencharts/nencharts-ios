import SwiftUI

struct NenTextControl: View {
    let value: String
    let act: (Any) -> Void

    @Environment(\.nenTheme) private var theme

    var body: some View {
        NenDraftField(spec: NenSpec(kind: "text", theme: theme), part: "field", shown: value, identifier: "text") { text in
            if text != value { act(text) }
            return text
        }
    }
}
