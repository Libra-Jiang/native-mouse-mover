import Foundation
import MouseMoverCore

private var assertions = 0

private func expect(
    _ condition: @autoclosure () -> Bool,
    _ message: String,
    file: StaticString = #filePath,
    line: UInt = #line
) {
    assertions += 1
    guard condition() else {
        fputs("FAIL: \(message) (\(file):\(line))\n", stderr)
        exit(EXIT_FAILURE)
    }
}

let policy = IdlePolicy(idleThreshold: 60)

expect(
    !policy.shouldMove(isRunning: true, isSystemSleeping: false, idleSeconds: 59.9),
    "should not move before the idle threshold"
)
expect(
    policy.shouldMove(isRunning: true, isSystemSleeping: false, idleSeconds: 60),
    "should move at the idle threshold"
)
expect(
    !policy.shouldMove(isRunning: false, isSystemSleeping: false, idleSeconds: 600),
    "stopped app should never move the pointer"
)
expect(
    !policy.shouldMove(isRunning: true, isSystemSleeping: true, idleSeconds: 600),
    "sleeping system should pause movement"
)
expect(
    !policy.shouldMove(isRunning: true, isSystemSleeping: false, idleSeconds: .infinity),
    "infinite idle value should be rejected"
)
expect(
    !policy.shouldMove(isRunning: true, isSystemSleeping: false, idleSeconds: .nan),
    "NaN idle value should be rejected"
)

var planner = CursorMovementPlanner()
expect(planner.nextDelta() == CursorDelta(x: 1, y: 1), "first delta")
expect(planner.nextDelta() == CursorDelta(x: -1, y: -1), "second delta")
expect(planner.nextDelta() == CursorDelta(x: 1, y: -1), "third delta")
expect(planner.nextDelta() == CursorDelta(x: -1, y: 1), "fourth delta")
expect(planner.nextDelta() == CursorDelta(x: 1, y: 1), "delta sequence should repeat")

print("CoreTests passed: \(assertions) assertions")
