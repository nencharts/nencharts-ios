import SwiftUI
import UIKit
import UIKit.UIGestureRecognizerSubclass

struct NenTouchDownObserver: UIViewRepresentable {
    let onTouchDown: () -> Void

    func makeUIView(context: Context) -> NenTouchDownView {
        let view = NenTouchDownView()
        view.onTouchDown = onTouchDown
        return view
    }

    func updateUIView(_ uiView: NenTouchDownView, context: Context) {
        uiView.onTouchDown = onTouchDown
    }
}

final class NenTouchDownView: UIView {
    var onTouchDown: () -> Void = {}
    private let recognizer = NenTouchDownRecognizer(target: nil, action: nil)

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        recognizer.cancelsTouchesInView = false
        recognizer.delaysTouchesBegan = false
        recognizer.delaysTouchesEnded = false
        recognizer.owner = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        recognizer.view?.removeGestureRecognizer(recognizer)
        window?.addGestureRecognizer(recognizer)
    }
}

private final class NenTouchDownRecognizer: UIGestureRecognizer {
    weak var owner: NenTouchDownView?

    override func canPrevent(_ other: UIGestureRecognizer) -> Bool {
        false
    }

    override func canBePrevented(by other: UIGestureRecognizer) -> Bool {
        false
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        if let owner, touches.contains(where: { owner.bounds.contains($0.location(in: owner)) }) {
            owner.onTouchDown()
        }
        state = .failed
    }
}
