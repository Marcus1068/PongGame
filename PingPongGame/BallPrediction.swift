// BallPrediction.swift
//
// Where a moving ball will cross a vertical line, including bounces off the
// top and bottom walls and the curve of a spinning ball. The computer opponent
// uses it to judge whether it can still reach the ball from a position closer
// to the net.

import CoreGraphics

/// Predicts the ball's path across the court.
enum BallPrediction {
    /// Seconds until a ball moving at `velocity` reaches the line at `lineX`,
    /// or `nil` when it isn't heading there.
    static func time(toReach lineX: CGFloat, from ball: CGPoint, velocity: CGVector) -> CGFloat? {
        guard velocity.dx != 0 else { return nil }
        let time = (lineX - ball.x) / velocity.dx
        return time >= 0 ? time : nil
    }

    /// Height at which the ball's center crosses the line at `lineX`, after
    /// any bounces off the walls, or `nil` when it isn't heading there.
    ///
    /// - Parameters:
    ///   - court: The playing field; the ball bounces off its top and bottom.
    ///   - ballRadius: The ball's radius, which keeps its center off the walls.
    static func height(
        atLine lineX: CGFloat,
        from ball: CGPoint,
        velocity: CGVector,
        court: CGRect,
        ballRadius: CGFloat
    ) -> CGFloat? {
        guard let time = time(toReach: lineX, from: ball, velocity: velocity) else { return nil }
        let lowest = court.minY + ballRadius
        let span = court.maxY - ballRadius - lowest
        guard span > 0 else { return ball.y }

        // Unfold the bounces: the path is a straight line on a strip twice the
        // court's height, folded back at the top wall.
        let period = span * 2
        var offset = (ball.y - lowest + velocity.dy * time).truncatingRemainder(dividingBy: period)
        if offset < 0 {
            offset += period
        }
        return lowest + (offset <= span ? offset : period - offset)
    }

    /// Step used to follow a curving ball, in seconds.
    static let spinStep: CGFloat = 1.0 / 120.0

    /// Height at which a possibly spinning ball's center crosses the line at
    /// `lineX`, or `nil` when it isn't heading there.
    ///
    /// The curve is followed in small steps with the same math the scene
    /// uses, until a wall takes the spin off; the rest of the path is straight.
    static func height(atLine lineX: CGFloat, for flight: BallFlight, court: CGRect, ballRadius: CGFloat) -> CGFloat? {
        guard flight.spin != 0, flight.speedMultiplier > 0 else {
            return height(
                atLine: lineX,
                from: flight.position,
                velocity: flight.velocity,
                court: court,
                ballRadius: ballRadius
            )
        }
        guard var remaining = time(toReach: lineX, from: flight.position, velocity: flight.velocity) else { return nil }

        let lowest = court.minY + ballRadius
        let highest = court.maxY - ballRadius
        var ball = flight
        while remaining > 0, ball.spin != 0 {
            let step = min(spinStep, remaining)
            // The ball's own clock runs `speedMultiplier` times faster than
            // real time, so both the curve and the base speed scale with it.
            BallSpin.advance(
                velocity: &ball.velocity,
                spin: &ball.spin,
                baseSpeed: ball.baseSpeed * ball.speedMultiplier,
                ballTime: step * ball.speedMultiplier
            )
            ball.position.x += ball.velocity.dx * step
            ball.position.y += ball.velocity.dy * step
            if ball.position.y <= lowest || ball.position.y >= highest {
                ball.velocity.dy *= -1
                ball.spin = 0
                ball.position.y = min(max(ball.position.y, lowest), highest)
            }
            remaining -= step
        }
        guard remaining > 0 else { return ball.position.y }
        return height(
            atLine: lineX,
            from: ball.position,
            velocity: ball.velocity,
            court: court,
            ballRadius: ballRadius
        ) ?? ball.position.y
    }
}
