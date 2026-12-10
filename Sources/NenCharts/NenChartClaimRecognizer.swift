import UIKit
import UIKit.UIGestureRecognizerSubclass

final class NenChartClaimRecognizer: UIGestureRecognizer {
    private static let millisecondsPerSecond = 1000.0

    weak var chart: NenChartHandle?

    private var touch: UITouch?
    private var origin = CGPoint.zero
    private var downAt: TimeInterval = 0
    private var count = 0

    override func shouldBeRequiredToFail(by other: UIGestureRecognizer) -> Bool {
        guard let scroll = other.view as? UIScrollView else { return false }
        return other === scroll.panGestureRecognizer
    }

    override func canPrevent(_ other: UIGestureRecognizer) -> Bool {
        false
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesBegan(touches, with: event)
        if count == 0 {
            touch = touches.first
            origin = touch?.location(in: view) ?? .zero
            downAt = touch?.timestamp ?? 0
            perform(
                #selector(longPressElapsed),
                with: nil,
                afterDelay: NenChartHandle.longPressMs / Self.millisecondsPerSecond,
                inModes: [.common]
            )
        }
        count += touches.count
        ask(at: event.timestamp)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesMoved(touches, with: event)
        ask(at: event.timestamp)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesEnded(touches, with: event)
        lift(touches.count, finishingAs: .ended)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesCancelled(touches, with: event)
        lift(touches.count, finishingAs: .cancelled)
    }

    override func reset() {
        super.reset()
        NSObject.cancelPreviousPerformRequests(withTarget: self, selector: #selector(longPressElapsed), object: nil)
        touch = nil
        count = 0
    }

    @objc private func longPressElapsed() {
        ask(at: CACurrentMediaTime())
    }

    private func lift(_ lifted: Int, finishingAs finished: UIGestureRecognizer.State) {
        count -= lifted
        if state == .possible {
            state = .failed
        } else if count == 0 {
            state = finished
        }
    }

    private func ask(at now: TimeInterval) {
        guard state == .possible else { return }
        guard let chart, let touch else {
            state = .failed
            return
        }
        let at = touch.location(in: view)
        let answer = chart.claim(
            originX: origin.x,
            originY: origin.y,
            x: at.x,
            y: at.y,
            pointerCount: UInt32(count),
            heldMs: (now - downAt) * Self.millisecondsPerSecond
        )
        switch answer {
        case .claim: state = .began
        case .yield: state = .failed
        case .undecided: break
        }
    }
}
