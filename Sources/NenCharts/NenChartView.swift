import QuartzCore
import UIKit

/// A view that draws one chart and forwards touches to it. It imports no React Native code, so any iOS host can use it.
///
/// Set `chartId` to the id of a chart created through the bindings. The view attaches its Metal layer when it is in a window and detaches it when it leaves, and it pauses the chart while the app is in the background.
@objc(NenChartView)
public final class NenChartView: UIView {
    private enum TouchPhase: UInt32 {
        case began = 0
        case moved = 1
        case ended = 2
        case cancelled = 3
    }

    private static let logTag = "NenChartSurfaceView"
    private static let millisecondsPerSecond = 1000.0
    private static let firstPointerId: UInt32 = 1
    private static let noPointerId: UInt32 = 0

    private var chart: NenChartHandle?
    private var surfaceToken: UInt64 = 0
    private let pointerIds = NSMapTable<UITouch, NSNumber>.weakToStrongObjects()
    private var nextPointerId = NenChartView.firstPointerId
    private var isClockLogged = false
    private let claimRecognizer = NenChartClaimRecognizer(target: nil, action: nil)

    /// The id of the chart to draw, as a decimal string. An empty string, the default, or an unknown id shows no chart. Changing it detaches the previous chart and attaches the new one.
    @objc public var chartId: String = "" {
        didSet {
            guard chartId != oldValue else { return }
            detachSurface(reason: "detach")
            chart = chartId.isEmpty ? nil : NenChartHandle(chartId: chartId)
            claimRecognizer.chart = chart
            if !chartId.isEmpty && chart == nil {
                NSLog("\(Self.logTag) no chart with chartId=\(chartId)")
            }
            if window != nil {
                attachMetalLayer()
            }
        }
    }

    /// Whether the Metal layer is opaque. The default is the layer's own default.
    @objc public var surfaceIsOpaque: Bool {
        get { layer.isOpaque }
        set { layer.isOpaque = newValue }
    }

    public override class var layerClass: AnyClass {
        CAMetalLayer.self
    }

    public override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    /// Detaches the chart and clears `chartId`. A host that reuses the view calls it before handing the view to another chart.
    @objc public func reset() {
        detachSurface(reason: "recycle detach")
        chart = nil
        claimRecognizer.chart = nil
        chartId = ""
        pointerIds.removeAllObjects()
    }

    public override func didMoveToWindow() {
        super.didMoveToWindow()
        guard chart != nil else { return }
        if window == nil {
            detachSurface(reason: "detach")
        } else {
            attachMetalLayer()
        }
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        sizeDrawable()
    }

    public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        postTouches(touches, phase: .began, event: event)
    }

    public override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        postTouches(touches, phase: .moved, event: event)
    }

    public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        postTouches(touches, phase: .ended, event: event)
        endGesture(for: touches)
    }

    public override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        postTouches(touches, phase: .cancelled, event: event)
        endGesture(for: touches)
    }

    private func configure() {
        isMultipleTouchEnabled = true
        claimRecognizer.cancelsTouchesInView = false
        claimRecognizer.delaysTouchesBegan = false
        claimRecognizer.delaysTouchesEnded = false
        addGestureRecognizer(claimRecognizer)
        NotificationCenter.default.addObserver(
            self, selector: #selector(applicationDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification, object: nil
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(applicationWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification, object: nil
        )
    }

    @objc private func applicationDidEnterBackground() {
        guard let chart else { return }
        NSLog("\(Self.logTag) pause chartId=\(chartId) ok=\(chart.pause(true))")
    }

    @objc private func applicationWillEnterForeground() {
        guard let chart else { return }
        NSLog("\(Self.logTag) resume chartId=\(chartId) ok=\(chart.pause(false))")
    }

    private func detachSurface(reason: String) {
        if let chart {
            NSLog("\(Self.logTag) \(reason) chartId=\(chartId) ok=\(chart.detach(surfaceToken))")
        }
        surfaceToken = 0
    }

    private func attachMetalLayer() {
        guard let chart, let metalLayer = layer as? CAMetalLayer else { return }
        let scale = applyContentsScale()
        surfaceToken = chart.attach(metalLayer, width: bounds.size.width, height: bounds.size.height, scale: scale)
        NSLog("\(Self.logTag) attach chartId=\(chartId) ok=\(surfaceToken != 0)")
    }

    private func applyContentsScale() -> CGFloat {
        var scale = traitCollection.displayScale
        if scale == 0 {
            scale = UIScreen.main.scale
        }
        layer.contentsScale = scale
        return scale
    }

    private func sizeDrawable() {
        let scale = applyContentsScale()
        let size = bounds.size
        let isResized = chart?.resize(width: size.width, height: size.height, scale: scale) ?? false
        NSLog(
            "\(Self.logTag) drawable chartId=\(chartId) px=\(Int((size.width * scale).rounded()))x\(Int((size.height * scale).rounded())) scale=\(scale) resize=\(isResized)"
        )
    }

    private func pointerId(for touch: UITouch, assigning: Bool) -> UInt32 {
        if let known = pointerIds.object(forKey: touch) {
            return known.uint32Value
        }
        guard assigning else { return Self.noPointerId }
        let assigned = nextPointerId
        nextPointerId += 1
        pointerIds.setObject(NSNumber(value: assigned), forKey: touch)
        return assigned
    }

    private func postTouches(_ touches: Set<UITouch>, phase: TouchPhase, event: UIEvent?) {
        guard let chart else { return }
        var count = 0
        var firstMs = 0.0
        for touch in touches {
            let pointer = pointerId(for: touch, assigning: phase == .began)
            if pointer == Self.noPointerId { continue }
            // Without the coalesced samples the core sees one a frame, and the 100 ms
            // least-squares velocity behind the fling is wrong.
            var samples = phase == .moved ? (event?.coalescedTouches(for: touch) ?? []) : []
            if samples.isEmpty {
                samples = [touch]
            }
            for sample in samples {
                let at = sample.location(in: self)
                let tMs = sample.timestamp * Self.millisecondsPerSecond
                if count == 0 {
                    firstMs = tMs
                }
                count += 1
                chart.appendPointer(pointer, phase: phase.rawValue, x: at.x, y: at.y, tMs: tMs)
            }
            if phase.rawValue >= TouchPhase.ended.rawValue {
                pointerIds.removeObject(forKey: touch)
            }
        }
        guard count > 0 else { return }
        if !isClockLogged {
            isClockLogged = true
            NSLog("\(Self.logTag) clock touch=\(firstMs) media=\(CACurrentMediaTime() * Self.millisecondsPerSecond)")
        }
        chart.postPointers()
    }

    private func endGesture(for touches: Set<UITouch>) {
        for touch in touches {
            pointerIds.removeObject(forKey: touch)
        }
        if pointerIds.count == 0 {
            NSLog("\(Self.logTag) pointer ids drained")
        }
    }
}
