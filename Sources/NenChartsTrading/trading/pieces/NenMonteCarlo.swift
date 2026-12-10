import SwiftUI

@MainActor
struct NenMonteCarlo: View {
    let panel: NenMonteCarloPanel
    let run: () -> Void
    let setOption: (String, Any) -> Void
    @Environment(\.nenTheme) private var theme

    private enum Constant {
        static let optionsSectionId = "options"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            NenSettingsRows(
                sections: [NenSection(id: Constant.optionsSectionId, rows: panel.options, title: "")],
                change: setOption
            )
            HStack(spacing: theme.size(NenTokenName.gapBase)) {
                NenButton(model: panel.runButton, act: { _ in run() })
                if let hint = panel.hint {
                    Text(hint).foregroundColor(theme.color(NenTokenName.objectSecondary))
                }
            }
            ForEach(panel.sections, id: \.key) { section in
                sectionView(section)
            }
        }
        .nenIdentifier("monteCarlo")
    }

    private func sectionView(_ section: NenMonteCarloSection) -> some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            if let title = section.title {
                Text(title).foregroundColor(theme.color(NenTokenName.objectStrong))
            }
            NenMetricTiles(items: section.items, identifier: "monteCarlo." + section.key.rawValue)
            if let warning = section.warning {
                Text(warning).foregroundColor(theme.color(NenTradingTokenName.negative))
            }
            NenDataTableView(model: section.table)
            NenEquityPaths(paths: section.paths, width: panel.pathsWidth, height: panel.pathsHeight)
        }
    }
}

private struct NenEquityPaths: View {
    let paths: [String]
    let width: Double
    let height: Double
    @Environment(\.nenTheme) private var theme

    private enum Constant {
        static let pathOpacity = 0.5
    }

    var body: some View {
        Canvas { context, size in
            guard width > 0, height > 0 else { return }
            let scaleX = size.width / width
            let scaleY = size.height / height
            for points in paths {
                var path = Path()
                for (index, point) in Self.points(of: points).enumerated() {
                    let scaled = CGPoint(x: point.x * scaleX, y: point.y * scaleY)
                    if index == 0 {
                        path.move(to: scaled)
                    } else {
                        path.addLine(to: scaled)
                    }
                }
                context.stroke(
                    path,
                    with: .color(theme.color(NenTokenName.objectSecondary).opacity(Constant.pathOpacity)),
                    lineWidth: theme.size(NenTokenName.borderWidth)
                )
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: CGFloat(height))
        .accessibilityHidden(true)
    }

    private static func points(of text: String) -> [CGPoint] {
        text.split(separator: " ").compactMap { pair in
            let values = pair.split(separator: ",").compactMap { Double($0) }
            return values.count == 2 ? CGPoint(x: values[0], y: values[1]) : nil
        }
    }
}
