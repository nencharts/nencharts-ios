import SwiftUI

@MainActor
struct NenMonteCarlo: View {
    let panel: NenMonteCarloPanel
    let run: () -> Void
    let setOption: (String, Any) -> Void
    var units: [String: String] = [:]
    var showsRunButton = true
    @Environment(\.nenTheme) private var theme

    private enum Constant {
        static let optionsSectionId = "options"
        static let warningIcon = "warning"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.size(NenTokenName.gapBase)) {
            NenStrategySettingGroups(
                groups: [
                    NenStrategySettingsGroup(
                        id: Constant.optionsSectionId,
                        rows: panel.options.map { NenStrategySettingRow(isDefault: false, layout: .inline, row: $0, unit: units[$0.id]) },
                        title: ""
                    )
                ],
                change: setOption
            )
            HStack(spacing: theme.size(NenTokenName.gapBase)) {
                if showsRunButton {
                    NenButton(model: panel.runButton, act: { _ in run() })
                }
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
            if let warning = section.warning {
                HStack(spacing: theme.size(NenTokenName.gapSmall)) {
                    NenIcon(Constant.warningIcon, size: theme.size(NenTokenName.iconSize))
                    Text(warning)
                }
                .foregroundColor(theme.color(NenTradingTokenName.warning))
                .nenIdentifier("monteCarlo.warning")
            }
            NenEquityPaths(
                paths: section.paths, medianPath: section.medianPath, baselineY: section.baselineY,
                width: panel.pathsWidth, height: panel.pathsHeight
            )
            NenDataTableView(model: section.table)
            VStack(spacing: 0) {
                ForEach(section.chances, id: \.key) { chance in
                    HStack {
                        Text(chance.label).foregroundColor(theme.color(NenTokenName.objectSecondary))
                        Spacer(minLength: theme.size(NenTokenName.gapBase))
                        Text(chance.text).foregroundColor(theme.color(of: chance.tone) ?? theme.color(NenTokenName.objectStrong))
                    }
                    .padding(.vertical, theme.size(NenTokenName.gapSmall))
                    .accessibilityElement(children: .combine)
                    .nenIdentifier("monteCarlo.chance." + chance.key)
                }
            }
        }
        .nenIdentifier("monteCarlo." + section.key.rawValue)
    }
}

private struct NenEquityPaths: View {
    let paths: [String]
    let medianPath: String
    let baselineY: Double
    let width: Double
    let height: Double
    @Environment(\.nenTheme) private var theme

    private enum Constant {
        static let pathOpacity = 0.5
        static let medianLineScale: CGFloat = 2
        static let baselineDash: [CGFloat] = [2, 3]
    }

    var body: some View {
        Canvas { context, size in
            guard width > 0, height > 0 else { return }
            let scaleX = size.width / width
            let scaleY = size.height / height
            func line(_ points: String) -> Path {
                var path = Path()
                for (index, point) in Self.points(of: points).enumerated() {
                    let scaled = CGPoint(x: point.x * scaleX, y: point.y * scaleY)
                    if index == 0 {
                        path.move(to: scaled)
                    } else {
                        path.addLine(to: scaled)
                    }
                }
                return path
            }
            let lineWidth = theme.size(NenTokenName.borderWidth)
            var baseline = Path()
            baseline.move(to: CGPoint(x: 0, y: baselineY * scaleY))
            baseline.addLine(to: CGPoint(x: size.width, y: baselineY * scaleY))
            context.stroke(
                baseline,
                with: .color(theme.color(NenTokenName.objectSecondary)),
                style: StrokeStyle(lineWidth: lineWidth, dash: Constant.baselineDash)
            )
            for points in paths {
                context.stroke(
                    line(points),
                    with: .color(theme.color(NenTokenName.objectSecondary).opacity(Constant.pathOpacity)),
                    lineWidth: lineWidth
                )
            }
            context.stroke(
                line(medianPath),
                with: .color(theme.color(NenTokenName.backgroundInteractive)),
                lineWidth: lineWidth * Constant.medianLineScale
            )
        }
        .frame(maxWidth: .infinity)
        .frame(height: CGFloat(height))
        .accessibilityHidden(true)
        .nenIdentifier("monteCarlo.paths")
    }

    private static func points(of text: String) -> [CGPoint] {
        text.split(separator: " ").compactMap { pair in
            let values = pair.split(separator: ",").compactMap { Double($0) }
            return values.count == 2 ? CGPoint(x: values[0], y: values[1]) : nil
        }
    }
}
