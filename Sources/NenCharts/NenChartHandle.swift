import Foundation
import QuartzCore

@objc public enum NenChartClaimAnswer: Int {
    case undecided
    case claim
    case yield
}

@objc(NenChartHandle)
public final class NenChartHandle: NSObject {
    @objc public static let longPressMs = claimLongPressMs()

    private let chart: ChartHandle
    private var pointers = Data()

    @objc public init?(chartId: String) {
        guard let id = UInt64(chartId), let chart = try? ChartHandle.byId(id: id) else {
            return nil
        }
        self.chart = chart
        super.init()
    }

    @objc public func attach(_ layer: CAMetalLayer, width: Double, height: Double, scale: Double) -> UInt64 {
        let handle = UInt64(UInt(bitPattern: Unmanaged.passUnretained(layer).toOpaque()))
        return (try? chart.attachMetalLayer(layer: handle, width: width, height: height, scale: scale)) ?? 0
    }

    @objc public func detach(_ token: UInt64) -> Bool {
        (try? chart.detachSurface(token: token)) != nil
    }

    @objc public func resize(width: Double, height: Double, scale: Double) -> Bool {
        dispatch("resize", "{\"width\":\(width),\"height\":\(height),\"dpr\":\(scale)}")
    }

    @objc public func pause(_ paused: Bool) -> Bool {
        dispatch("pause", "{\"paused\":\(paused)}")
    }

    @objc public func appendPointer(_ pointer: UInt32, phase: UInt32, x: Double, y: Double, tMs: Double) {
        append(Int32(bitPattern: pointer))
        pointers.append(contentsOf: [UInt8(truncatingIfNeeded: phase), 0, 0, 0])
        append(x.bitPattern)
        append(y.bitPattern)
        append(tMs.bitPattern)
    }

    @objc public func postPointers() {
        _ = dispatch("pointers", "{}", pointers)
        pointers.removeAll(keepingCapacity: true)
    }

    @objc public func registerImage(_ name: String, imageId: UInt32, width: Int, height: Int, rgba: Data) throws {
        let args = try JSONSerialization.data(
            withJSONObject: ["name": name, "id": imageId, "width": width, "height": height]
        )
        _ = try chart.command(name: "registerImage", argsJson: String(decoding: args, as: UTF8.self), bytes: rgba)
    }

    @objc public func claim(
        originX: Double, originY: Double, x: Double, y: Double, pointerCount: UInt32, heldMs: Double
    ) -> NenChartClaimAnswer {
        switch chart.claim(originX: originX, originY: originY, x: x, y: y, pointerCount: pointerCount, heldMs: heldMs) {
        case .undecided: return .undecided
        case .claim: return .claim
        case .yield: return .yield
        }
    }

    private func dispatch(_ name: String, _ argsJson: String, _ bytes: Data? = nil) -> Bool {
        (try? chart.command(name: name, argsJson: argsJson, bytes: bytes)) != nil
    }

    private func append<T: FixedWidthInteger>(_ value: T) {
        withUnsafeBytes(of: value.littleEndian) { pointers.append(contentsOf: $0) }
    }
}
