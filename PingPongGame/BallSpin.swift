// BallSpin.swift
//
// Spin a paddle gives the ball by moving up or down as it hits. The ball then
// curves in that direction, less and less as the spin wears off, and a bounce
// off the top or bottom wall takes the spin away. Kept free of SpriteKit so
// the scene and the computer's ball prediction share the same, testable math.

import CoreGraphics
import Foundation

/// How paddle movement turns into spin, and how spin bends the ball's path.
enum BallSpin {
    /// Paddle speed, in court heights per second, below which a hit gets no
    /// spin, so tracking the ball calmly still plays it straight.
    static let deadZoneSpeed: CGFloat = 0.2

    /// Paddle speed, in court heights per second, that gives full spin. A
    /// controller stick or a quick finger reaches it; the Mac's keys get
    /// about half.
    static let fullSpinSpeed: CGFloat = 1.0

    /// Sideways acceleration at full spin, as a share of the base ball speed
    /// per second squared of ball time.
    static let curveAcceleration: CGFloat = 0.28

    /// Seconds of ball time over which spin fades to about a third.
    static let decayTime: CGFloat = 0.9

    /// Steepest the ball may get from spin alone, as vertical speed per unit of
    /// horizontal speed, so a curve never sends the ball nearly straight up.
    static let maxSlope: CGFloat = 1.2

    /// Spin magnitude from which a hit counts as a deliberate spin shot.
    static let spinShotThreshold: CGFloat = 0.5

    /// Spin from -1 (curving down) to 1 (curving up) for a paddle moving at
    /// `paddleSpeed` points per second on a court `courtHeight` points high.
    static func spin(forPaddleSpeed paddleSpeed: CGFloat, courtHeight: CGFloat) -> CGFloat {
        guard courtHeight > 0 else { return 0 }
        let heightsPerSecond = abs(paddleSpeed) / courtHeight
        guard heightsPerSecond > deadZoneSpeed else { return 0 }
        let strength = min((heightsPerSecond - deadZoneSpeed) / (fullSpinSpeed - deadZoneSpeed), 1)
        return paddleSpeed > 0 ? strength : -strength
    }

    /// Bends `velocity` by `spin` over `ballTime` seconds, then lets the spin
    /// fade by the same amount of time.
    ///
    /// - Parameters:
    ///   - velocity: The ball's velocity; only its vertical part changes.
    ///   - spin: The ball's spin, -1...1, which fades toward zero.
    ///   - baseSpeed: The court's unboosted ball speed, which scales the curve
    ///     so it looks the same on every court size.
    ///   - ballTime: Seconds of ball time, which is real time multiplied by
    ///     the current speed multiplier.
    static func advance(velocity: inout CGVector, spin: inout CGFloat, baseSpeed: CGFloat, ballTime: CGFloat) {
        guard spin != 0, ballTime > 0 else { return }
        velocity.dy += spin * curveAcceleration * baseSpeed * ballTime
        let limit = abs(velocity.dx) * maxSlope
        velocity.dy = min(max(velocity.dy, -limit), limit)
        spin *= CGFloat(exp(-Double(ballTime / decayTime)))
        if abs(spin) < 0.001 {
            spin = 0
        }
    }
}
