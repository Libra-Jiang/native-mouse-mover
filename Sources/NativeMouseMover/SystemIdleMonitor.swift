import CoreGraphics
import Foundation

struct SystemIdleMonitor {
    private static let anyInputEventType = CGEventType(rawValue: UInt32.max)!

    func idleSeconds() -> TimeInterval {
        CGEventSource.secondsSinceLastEventType(
            .combinedSessionState,
            eventType: Self.anyInputEventType
        )
    }
}
