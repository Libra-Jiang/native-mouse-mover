import CoreGraphics
import MouseMoverCore

struct SystemCursorMover {
    func move(by delta: CursorDelta) -> Bool {
        guard let current = CGEvent(source: nil)?.location else {
            return false
        }

        let destination = CGPoint(
            x: current.x + CGFloat(delta.x),
            y: current.y + CGFloat(delta.y)
        )

        guard let event = CGEvent(
            mouseEventSource: nil,
            mouseType: .mouseMoved,
            mouseCursorPosition: destination,
            mouseButton: .left
        ) else {
            return false
        }

        event.post(tap: .cghidEventTap)
        return true
    }
}
