import SwiftUI

/// The colour of a badge, one per part of the `badge` spec.
public enum NenBadgeTone: String {
    case neutral
    case danger
    case warning
    case success
    case info
}

/// Draws `text` as a small pill in the colour of `tone`.
public struct NenBadge: View {
    public let text: String
    public let tone: NenBadgeTone

    @Environment(\.nenTheme) private var theme

    public init(_ text: String, tone: NenBadgeTone = .neutral) {
        self.text = text
        self.tone = tone
    }

    public var body: some View {
        Text(text)
            .lineLimit(1)
            .nenSurface(NenSpec(kind: "badge", theme: theme).style(tone.rawValue))
    }
}
