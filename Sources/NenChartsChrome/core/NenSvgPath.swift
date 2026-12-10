import CoreGraphics
import Foundation
import SwiftUI

/// Parses SVG path data into a `Path`, in the units of the data.
enum NenSvgPath {
    static func parse(_ data: String) -> Path {
        var reader = Reader(bytes: Array(data.utf8))
        var state = State()
        while let letter = reader.takeCommand() {
            if letter == Command.closeUpper || letter == Command.closeLower {
                state.close()
                continue
            }
            var command = letter
            repeat {
                guard state.apply(command, &reader) else { return state.path }
                if command == Command.moveUpper {
                    command = Command.lineUpper
                } else if command == Command.moveLower {
                    command = Command.lineLower
                }
            } while reader.hasNumber
        }
        return state.path
    }

    private enum Command {
        static let moveUpper = UInt8(ascii: "M")
        static let moveLower = UInt8(ascii: "m")
        static let lineUpper = UInt8(ascii: "L")
        static let lineLower = UInt8(ascii: "l")
        static let closeUpper = UInt8(ascii: "Z")
        static let closeLower = UInt8(ascii: "z")
    }

    private static let quarterTurn = Double.pi / 2
    private static let cubicArcFactor = 4.0 / 3.0
    private static let quarterAngleDivisor = 4.0
    private static let halfDivisor = 2.0
    private static let fullTurn = Double.pi * 2
    private static let straightAngleDegrees = 180.0

    private struct Reader {
        let bytes: [UInt8]
        var index = 0

        init(bytes: [UInt8]) {
            self.bytes = bytes
        }

        var hasNumber: Bool {
            var copy = self
            copy.skipSeparators()
            guard let byte = copy.peek else { return false }
            return Reader.isNumberStart(byte)
        }

        private var peek: UInt8? {
            index < bytes.count ? bytes[index] : nil
        }

        mutating func takeCommand() -> UInt8? {
            skipSeparators()
            guard let byte = peek, Reader.isLetter(byte) else { return nil }
            index += 1
            return byte
        }

        mutating func number() -> Double? {
            skipSeparators()
            let start = index
            if let byte = peek, byte == UInt8(ascii: "-") || byte == UInt8(ascii: "+") { index += 1 }
            var hasDot = false
            while let byte = peek {
                if Reader.isDigit(byte) {
                    index += 1
                } else if byte == UInt8(ascii: "."), !hasDot {
                    hasDot = true
                    index += 1
                } else {
                    break
                }
            }
            if let byte = peek, byte == UInt8(ascii: "e") || byte == UInt8(ascii: "E") {
                index += 1
                if let sign = peek, sign == UInt8(ascii: "-") || sign == UInt8(ascii: "+") { index += 1 }
                while let digit = peek, Reader.isDigit(digit) { index += 1 }
            }
            return Double(String(decoding: bytes[start ..< index], as: UTF8.self))
        }

        mutating func flag() -> Bool? {
            skipSeparators()
            guard let byte = peek, byte == UInt8(ascii: "0") || byte == UInt8(ascii: "1") else { return nil }
            index += 1
            return byte == UInt8(ascii: "1")
        }

        private mutating func skipSeparators() {
            while let byte = peek, byte == UInt8(ascii: ",") || byte == UInt8(ascii: " ") || byte == UInt8(ascii: "\n")
                || byte == UInt8(ascii: "\t") || byte == UInt8(ascii: "\r")
            {
                index += 1
            }
        }

        private static func isDigit(_ byte: UInt8) -> Bool {
            byte >= UInt8(ascii: "0") && byte <= UInt8(ascii: "9")
        }

        private static func isNumberStart(_ byte: UInt8) -> Bool {
            isDigit(byte) || byte == UInt8(ascii: ".") || byte == UInt8(ascii: "-") || byte == UInt8(ascii: "+")
        }

        private static func isLetter(_ byte: UInt8) -> Bool {
            (byte >= UInt8(ascii: "a") && byte <= UInt8(ascii: "z")) || (byte >= UInt8(ascii: "A") && byte <= UInt8(ascii: "Z"))
        }
    }

    private struct State {
        var path = Path()
        var current = CGPoint.zero
        var subpathStart = CGPoint.zero
        var lastCubicControl: CGPoint?
        var lastQuadControl: CGPoint?

        mutating func close() {
            path.closeSubpath()
            current = subpathStart
            lastCubicControl = nil
            lastQuadControl = nil
        }

        mutating func apply(_ command: UInt8, _ reader: inout Reader) -> Bool {
            let isRelative = command >= UInt8(ascii: "a")
            let origin = isRelative ? current : .zero
            let cubicBefore = lastCubicControl
            let quadBefore = lastQuadControl
            lastCubicControl = nil
            lastQuadControl = nil
            switch UInt8(ascii: Unicode.Scalar(command & ~UInt8(0x20))) {
            case UInt8(ascii: "M"):
                guard let point = Self.point(&reader, origin) else { return false }
                path.move(to: point)
                current = point
                subpathStart = point
            case UInt8(ascii: "L"):
                guard let point = Self.point(&reader, origin) else { return false }
                path.addLine(to: point)
                current = point
            case UInt8(ascii: "H"):
                guard let x = reader.number() else { return false }
                current = CGPoint(x: x + origin.x, y: current.y)
                path.addLine(to: current)
            case UInt8(ascii: "V"):
                guard let y = reader.number() else { return false }
                current = CGPoint(x: current.x, y: y + origin.y)
                path.addLine(to: current)
            case UInt8(ascii: "C"):
                guard let first = Self.point(&reader, origin), let second = Self.point(&reader, origin),
                      let end = Self.point(&reader, origin) else { return false }
                addCubic(first, second, end)
            case UInt8(ascii: "S"):
                guard let second = Self.point(&reader, origin), let end = Self.point(&reader, origin) else { return false }
                addCubic(Self.reflect(cubicBefore, about: current), second, end)
            case UInt8(ascii: "Q"):
                guard let control = Self.point(&reader, origin), let end = Self.point(&reader, origin) else { return false }
                addQuad(control, end)
            case UInt8(ascii: "T"):
                guard let end = Self.point(&reader, origin) else { return false }
                addQuad(Self.reflect(quadBefore, about: current), end)
            case UInt8(ascii: "A"):
                guard let rx = reader.number(), let ry = reader.number(), let rotation = reader.number(),
                      let isLarge = reader.flag(), let isSweep = reader.flag(),
                      let end = Self.point(&reader, origin) else { return false }
                addArc(radius: CGSize(width: rx, height: ry), rotationDegrees: rotation, isLarge: isLarge, isSweep: isSweep, end: end)
            default:
                return false
            }
            return true
        }

        private static func point(_ reader: inout Reader, _ origin: CGPoint) -> CGPoint? {
            guard let x = reader.number(), let y = reader.number() else { return nil }
            return CGPoint(x: x + origin.x, y: y + origin.y)
        }

        private static func reflect(_ control: CGPoint?, about center: CGPoint) -> CGPoint {
            guard let control else { return center }
            return CGPoint(x: center.x * 2 - control.x, y: center.y * 2 - control.y)
        }

        private mutating func addCubic(_ first: CGPoint, _ second: CGPoint, _ end: CGPoint) {
            path.addCurve(to: end, control1: first, control2: second)
            current = end
            lastCubicControl = second
        }

        private mutating func addQuad(_ control: CGPoint, _ end: CGPoint) {
            path.addQuadCurve(to: end, control: control)
            current = end
            lastQuadControl = control
        }

        private mutating func addArc(radius: CGSize, rotationDegrees: Double, isLarge: Bool, isSweep: Bool, end: CGPoint) {
            let start = current
            current = end
            if start == end { return }
            var rx = abs(Double(radius.width))
            var ry = abs(Double(radius.height))
            if rx == 0 || ry == 0 {
                path.addLine(to: end)
                return
            }
            let phi = rotationDegrees * Double.pi / NenSvgPath.straightAngleDegrees
            let cosPhi = cos(phi)
            let sinPhi = sin(phi)
            let halfDx = Double(start.x - end.x) / NenSvgPath.halfDivisor
            let halfDy = Double(start.y - end.y) / NenSvgPath.halfDivisor
            let x1 = cosPhi * halfDx + sinPhi * halfDy
            let y1 = -sinPhi * halfDx + cosPhi * halfDy
            let scale = (x1 * x1) / (rx * rx) + (y1 * y1) / (ry * ry)
            if scale > 1 {
                rx *= scale.squareRoot()
                ry *= scale.squareRoot()
            }
            let numerator = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1
            let denominator = rx * rx * y1 * y1 + ry * ry * x1 * x1
            let sign = isLarge == isSweep ? -1.0 : 1.0
            let coefficient = sign * max(0, numerator / denominator).squareRoot()
            let cx1 = coefficient * rx * y1 / ry
            let cy1 = -coefficient * ry * x1 / rx
            let centerX = cosPhi * cx1 - sinPhi * cy1 + Double(start.x + end.x) / NenSvgPath.halfDivisor
            let centerY = sinPhi * cx1 + cosPhi * cy1 + Double(start.y + end.y) / NenSvgPath.halfDivisor
            let theta1 = atan2((y1 - cy1) / ry, (x1 - cx1) / rx)
            let theta2 = atan2((-y1 - cy1) / ry, (-x1 - cx1) / rx)
            var delta = theta2 - theta1
            if isSweep, delta < 0 { delta += NenSvgPath.fullTurn }
            if !isSweep, delta > 0 { delta -= NenSvgPath.fullTurn }
            let segments = max(1, Int((abs(delta) / NenSvgPath.quarterTurn).rounded(.up)))
            let step = delta / Double(segments)
            let handle = NenSvgPath.cubicArcFactor * tan(step / NenSvgPath.quarterAngleDivisor)
            func pointAt(_ angle: Double) -> CGPoint {
                CGPoint(
                    x: centerX + rx * cos(angle) * cosPhi - ry * sin(angle) * sinPhi,
                    y: centerY + rx * cos(angle) * sinPhi + ry * sin(angle) * cosPhi
                )
            }
            func tangentAt(_ angle: Double) -> CGPoint {
                CGPoint(
                    x: -rx * sin(angle) * cosPhi - ry * cos(angle) * sinPhi,
                    y: -rx * sin(angle) * sinPhi + ry * cos(angle) * cosPhi
                )
            }
            for index in 0 ..< segments {
                let from = theta1 + Double(index) * step
                let to = from + step
                let startPoint = pointAt(from)
                let startTangent = tangentAt(from)
                let endPoint = index == segments - 1 ? end : pointAt(to)
                let endTangent = tangentAt(to)
                path.addCurve(
                    to: endPoint,
                    control1: CGPoint(x: startPoint.x + handle * startTangent.x, y: startPoint.y + handle * startTangent.y),
                    control2: CGPoint(x: endPoint.x - handle * endTangent.x, y: endPoint.y - handle * endTangent.y)
                )
            }
        }
    }
}
