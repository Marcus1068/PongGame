// MirrorAI.swift
//
// Target height for the computer's "Mirror" play style.

import CoreGraphics

/// The "Mirror" opponent copies the human paddle across the center line while
/// the ball travels away from it, then hands over to tracking the ball as the
/// ball approaches, so it keeps its style but can still return shots.
enum MirrorAI {
    /// Share of the court, measured from the player's side, after which the
    /// computer follows the ball completely.
    static let fullTrackingShare: CGFloat = 2.0 / 3.0

    /// Returns the height the computer paddle (on the left) should move toward.
    /// - Parameters:
    ///   - ball: Current ball position.
    ///   - ballVelocity: Current ball velocity; negative `dx` means the ball
    ///     is moving toward the computer.
    ///   - playerPaddleY: Height of the human paddle on the right.
    ///   - court: The playing field.
    static func targetY(ball: CGPoint, ballVelocity: CGVector, playerPaddleY: CGFloat, court: CGRect) -> CGFloat {
        let mirroredY = court.midY - (playerPaddleY - court.midY)
        guard ballVelocity.dx < 0, court.width > 0 else { return mirroredY }

        // 0 right after the player's hit, 1 once the ball has covered
        // `fullTrackingShare` of the way to the computer.
        let travelled = (court.maxX - ball.x) / court.width
        let ballWeight = min(max(travelled / fullTrackingShare, 0), 1)
        return mirroredY + (ball.y - mirroredY) * ballWeight
    }
}
