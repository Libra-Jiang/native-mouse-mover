import ApplicationServices
import CoreGraphics
import Foundation
import MouseMoverCore

struct DiagnosticReport: Codable {
    let appVersion: String
    let architecture: String
    let idleSeconds: Double
    let postEventAccess: Bool
    let accessibilityTrusted: Bool
}

struct MovementCheckReport: Codable {
    let before: Point
    let after: Point
    let eventPosted: Bool
    let pointerMoved: Bool
}

struct Point: Codable {
    let x: Double
    let y: Double

    init(_ point: CGPoint) {
        x = point.x
        y = point.y
    }
}

func makeDiagnosticReport() -> DiagnosticReport {
    DiagnosticReport(
        appVersion: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "development",
        architecture: currentArchitecture(),
        idleSeconds: SystemIdleMonitor().idleSeconds(),
        postEventAccess: CGPreflightPostEventAccess(),
        accessibilityTrusted: AXIsProcessTrusted()
    )
}

func runMovementCheck() -> MovementCheckReport {
    let before = CGEvent(source: nil)?.location ?? .zero
    var planner = CursorMovementPlanner()
    var posted = false

    for _ in 0..<4 {
        posted = SystemCursorMover().move(by: planner.nextDelta()) || posted
        Thread.sleep(forTimeInterval: 0.02)
        if CGEvent(source: nil)?.location != before {
            break
        }
    }

    let after = CGEvent(source: nil)?.location ?? .zero
    return MovementCheckReport(
        before: Point(before),
        after: Point(after),
        eventPosted: posted,
        pointerMoved: after != before
    )
}

private func currentArchitecture() -> String {
#if arch(arm64)
    return "arm64"
#elseif arch(x86_64)
    return "x86_64"
#else
    return "unknown"
#endif
}
