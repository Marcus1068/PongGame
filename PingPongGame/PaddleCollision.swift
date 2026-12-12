// PaddleCollision.swift
//
// Swept ball-versus-paddle test for PongScene. Checking only where the ball
// ends up each frame lets a fast ball jump over a paddle in one step, so this
// tests the whole path the ball travelled during the frame instead.

import CoreGraphics

/// Geometry for finding where a moving ball first touches a paddle.
enum PaddleCollision {
    /// Returns the ball center at the moment it first touched the paddle while
    /// moving from `start` to `end`, or `nil` when the path misses the paddle.
    ///
    /// The ball is treated as its enclosing square, the same arcade-style
    /// approximation the scene has always used, so the test reduces to a line
    /// segment against the paddle rectangle grown by the ball radius.
    static func contactPoint(
        from start: CGPoint,
        to end: CGPoint,
        ballRadius: CGFloat,
        paddleFrame: CGRect
    ) -> CGPoint? {
        let target = paddleFrame.insetBy(dx: -ballRadius, dy: -ballRadius)
        let delta = CGVector(dx: end.x - start.x, dy: end.y - start.y)

        // Slab method: narrow the part of the path (0...1) that lies inside the
        // target on each axis; the path hits when both ranges overlap.
        var entry: CGFloat = 0
        var exit: CGFloat = 1
        let axes = [
            (origin: start.x, step: delta.dx, lower: target.minX, upper: target.maxX),
            (origin: start.y, step: delta.dy, lower: target.minY, upper: target.maxY)
        ]
        for axis in axes {
            if axis.step == 0 {
                // No movement on this axis: the path is inside the slab or never.
                guard axis.origin >= axis.lower, axis.origin <= axis.upper else { return nil }
                continue
            }
            let first = (axis.lower - axis.origin) / axis.step
            let second = (axis.upper - axis.origin) / axis.step
            entry = max(entry, min(first, second))
            exit = min(exit, max(first, second))
            guard entry <= exit else { return nil }
        }

        return CGPoint(x: start.x + delta.dx * entry, y: start.y + delta.dy * entry)
    }
}
