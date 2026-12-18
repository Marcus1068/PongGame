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

    /// Returns where the ball should sit after touching a paddle that may
    /// itself have moved during the frame, or `nil` when it missed.
    ///
    /// The test runs in the paddle's own coordinates, so a paddle pushed toward
    /// the net cannot skip over the ball. A ball whose center was already past
    /// the paddle's center at the start of the frame is behind it and is never
    /// hit, so chasing a ball from behind doesn't pull it back in front.
    ///
    /// - Parameters:
    ///   - ball: Ball center at the start and end of the frame.
    ///   - paddle: Paddle center at the start and end of the frame.
    ///   - paddleSize: The paddle's width and height.
    ///   - ballRadius: The ball's radius.
    ///   - faceDirection: -1 when the paddle's face looks left (the right
    ///     paddle), 1 when it looks right (the left paddle).
    static func contactPoint(
        ball: (start: CGPoint, end: CGPoint),
        paddle: (start: CGPoint, end: CGPoint),
        paddleSize: CGSize,
        ballRadius: CGFloat,
        faceDirection: CGFloat
    ) -> CGPoint? {
        let localStart = CGPoint(x: ball.start.x - paddle.start.x, y: ball.start.y - paddle.start.y)
        let localEnd = CGPoint(x: ball.end.x - paddle.end.x, y: ball.end.y - paddle.end.y)
        // Behind the paddle: the ball's center is on the far side of its middle.
        guard localStart.x * faceDirection >= 0 else { return nil }

        let localFrame = CGRect(
            x: -paddleSize.width / 2,
            y: -paddleSize.height / 2,
            width: paddleSize.width,
            height: paddleSize.height
        )
        guard let local = contactPoint(
            from: localStart,
            to: localEnd,
            ballRadius: ballRadius,
            paddleFrame: localFrame
        ) else { return nil }
        return CGPoint(x: local.x + paddle.end.x, y: local.y + paddle.end.y)
    }
}
