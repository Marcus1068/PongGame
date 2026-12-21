// ComputerAdvanceSituation.swift
//
// A snapshot of the rally, as the computer sees it when deciding how far
// toward the net to stand.

import CoreGraphics

/// What the computer knows about the rally in one frame.
struct ComputerAdvanceSituation {
    /// The ball's center.
    let ball: CGPoint
    /// The ball's velocity in points per second, including speed boosts and
    /// slow motion.
    let ballVelocity: CGVector
    /// The playing field.
    let court: CGRect
    /// The ball's radius.
    let ballRadius: CGFloat
    /// The computer paddle's center.
    let paddle: CGPoint
    /// The computer paddle's width and height.
    let paddleSize: CGSize
    /// How fast the computer paddle moves up and down, in points per second.
    let verticalSpeed: CGFloat
    /// How far the player has moved toward the net, as a share of their zone
    /// from 0 (baseline) to 1 (as far as allowed).
    let playerAdvanceShare: CGFloat
    /// The ball's spin, -1...1, which curves its path.
    var ballSpin: CGFloat = 0
    /// The court's unboosted ball speed, which sets how strongly spin curves.
    var baseBallSpeed: CGFloat = 0
    /// How much faster than unboosted the ball moves right now.
    var ballSpeedMultiplier: CGFloat = 1

    /// The ball as the prediction needs it.
    var ballFlight: BallFlight {
        BallFlight(
            position: ball,
            velocity: ballVelocity,
            spin: ballSpin,
            baseSpeed: baseBallSpeed,
            speedMultiplier: ballSpeedMultiplier
        )
    }
}
