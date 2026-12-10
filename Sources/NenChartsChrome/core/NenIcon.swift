import SwiftUI

private struct NenIconDefinition: Decodable {
    let viewBox: String
    let paths: [NenIconPathDefinition]
}

private struct NenIconPathDefinition: Decodable {
    let d: String
    let fill: String?
    let stroke: String?
    let strokeWidth: Double?
    let strokeLinecap: String?
    let strokeLinejoin: String?
}

private struct NenIconStroke {
    let path: Path
    let style: StrokeStyle
}

private struct NenIconShape {
    let viewBox: CGRect
    let fills: [Path]
    let strokes: [NenIconStroke]
}

private enum NenIcons {
    private static let resourceName = "NenIcons"
    private static let resourceExtension = "json"
    private static let viewBoxFieldCount = 4
    private static let roundValue = "round"
    private static let squareValue = "square"
    private static let currentColor = "currentColor"
    private static let defaultStrokeWidth = 1.0

    static let shapes: [String: NenIconShape] = {
        guard let url = Bundle.module.url(forResource: resourceName, withExtension: resourceExtension),
              let data = try? Data(contentsOf: url),
              let definitions = try? JSONDecoder().decode([String: NenIconDefinition].self, from: data)
        else { return [:] }
        return definitions.compactMapValues(shape(of:))
    }()

    private static func shape(of definition: NenIconDefinition) -> NenIconShape? {
        let fields = definition.viewBox.split(separator: " ").compactMap { Double($0) }
        guard fields.count == viewBoxFieldCount else { return nil }
        var fills: [Path] = []
        var strokes: [NenIconStroke] = []
        for entry in definition.paths {
            let path = NenSvgPath.parse(entry.d)
            if entry.fill == currentColor { fills.append(path) }
            if entry.stroke == currentColor {
                let style = StrokeStyle(
                    lineWidth: entry.strokeWidth ?? defaultStrokeWidth,
                    lineCap: cap(entry.strokeLinecap),
                    lineJoin: join(entry.strokeLinejoin)
                )
                strokes.append(NenIconStroke(path: path, style: style))
            }
        }
        return NenIconShape(
            viewBox: CGRect(x: fields[0], y: fields[1], width: fields[2], height: fields[3]),
            fills: fills,
            strokes: strokes
        )
    }

    private static func cap(_ name: String?) -> CGLineCap {
        switch name {
        case roundValue: return .round
        case squareValue: return .square
        default: return .butt
        }
    }

    private static func join(_ name: String?) -> CGLineJoin {
        name == roundValue ? .round : .miter
    }
}

/// Draws the chrome icon `name` in the foreground style, scaled to a square of `size` points. An unknown name draws nothing.
public struct NenIcon: View {
    private let name: String
    private let width: CGFloat
    private let height: CGFloat

    public init(_ name: String, size: CGFloat) {
        self.name = name
        self.width = size
        self.height = size
    }

    /// Draws the icon `name` at `width` points wide, with the height its own shape needs.
    public init(_ name: String, width: CGFloat) {
        let viewBox = NenIcons.shapes[name]?.viewBox
        self.name = name
        self.width = width
        self.height = viewBox.map { width * $0.height / $0.width } ?? width
    }

    public var body: some View {
        Canvas { context, canvasSize in
            guard let shape = NenIcons.shapes[name] else { return }
            let scale = min(canvasSize.width / shape.viewBox.width, canvasSize.height / shape.viewBox.height)
            let transform = CGAffineTransform(scaleX: scale, y: scale)
                .translatedBy(x: -shape.viewBox.minX, y: -shape.viewBox.minY)
            for path in shape.fills {
                context.fill(path.applying(transform), with: .foreground)
            }
            for stroke in shape.strokes {
                var style = stroke.style
                style.lineWidth *= scale
                context.stroke(stroke.path.applying(transform), with: .foreground, style: style)
            }
        }
        .frame(width: width, height: height)
    }
}
