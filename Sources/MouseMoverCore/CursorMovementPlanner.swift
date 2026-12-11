import Foundation

public struct CursorDelta: Equatable, Sendable {
    public let x: Int
    public let y: Int

    public init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }
}

public struct CursorMovementPlanner: Sendable {
    private static let deltas = [
        CursorDelta(x: 1, y: 1),
        CursorDelta(x: -1, y: -1),
        CursorDelta(x: 1, y: -1),
        CursorDelta(x: -1, y: 1)
    ]

    private var index = 0

    public init() {}

    public mutating func nextDelta() -> CursorDelta {
        let delta = Self.deltas[index]
        index = (index + 1) % Self.deltas.count
        return delta
    }
}
