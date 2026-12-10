import SwiftUI

private struct NenThemeKey: EnvironmentKey {
    static let defaultValue = NenTheme()
}

extension EnvironmentValues {
    /// The mode and density the chrome draws with.
    public var nenTheme: NenTheme {
        get { self[NenThemeKey.self] }
        set { self[NenThemeKey.self] = newValue }
    }
}

extension View {
    /// Draws the chrome in `theme`, for this view and its descendants.
    public func nenTheme(_ theme: NenTheme) -> some View {
        environment(\.nenTheme, theme)
    }
}
