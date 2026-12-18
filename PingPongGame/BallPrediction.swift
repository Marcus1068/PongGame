// BallPrediction.swift
//
// Where a moving ball will cross a vertical line, including bounces off the
// top and bottom walls. The computer opponent uses it to judge whether it can
// still reach the ball from a position closer to the net.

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
}
