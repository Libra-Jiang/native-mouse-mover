import Foundation

public struct IdlePolicy: Equatable, Sendable {
    public let idleThreshold: TimeInterval

    public init(idleThreshold: TimeInterval = 60) {
        precondition(idleThreshold > 0)
        self.idleThreshold = idleThreshold
    }

    public func shouldMove(
        isRunning: Bool,
        isSystemSleeping: Bool,
        idleSeconds: TimeInterval
    ) -> Bool {
        isRunning &&
            !isSystemSleeping &&
            idleSeconds.isFinite &&
            idleSeconds >= idleThreshold
    }
}
