// PongScene+BallTrail.swift
//
// Draws fading afterimages behind the ball. They grow in number and spread
// out as the ball speeds up, so a fast ball stays easy to follow.

import SpriteKit

extension PongScene {
    /// Creates the afterimage nodes once; `updateBallTrail()` places them.
    func setupBallTrail() {
        ballTrailGhosts = (0..<GameConfig.ballTrailGhostCountRange.upperBound).map { _ in
            let ghost = SKShapeNode(circleOfRadius: ballRadius)
            ghost.lineWidth = 0
            ghost.strokeColor = .clear
            // Above the center line (-1), below the ball (0).
            ghost.zPosition = -0.5
            ghost.isHidden = true
            addChild(ghost)
            return ghost
        }
    }

    /// Colors the afterimages for the given theme and the rally's speed boosts.
    func applyBallTrailTheme(_ theme: VisualTheme) {
        let progress = BallTrailHistory.boostProgress(forRallyMultiplier: currentSpeedMultiplier)
        let color = theme.ballTrailColor(boostProgress: progress).skColor
        ballTrailGhosts.forEach { $0.fillColor = color }
        appliedTrailBoostProgress = progress
    }

    /// Records this frame's ball position and places the afterimages behind it.
    func updateBallTrail() {
        // A ball waiting to be served has no trail; it would only pile up
        // under the blinking ball.
        guard serveHoldRemaining == 0 else {
            clearBallTrail()
            return
        }
        ballTrailHistory.record(ball.position, at: playTime)
        let count = BallTrailHistory.ghostCount(forSpeedRatio: ballSpeedRatio)
        let boostProgress = BallTrailHistory.boostProgress(forRallyMultiplier: currentSpeedMultiplier)
        if boostProgress != appliedTrailBoostProgress {
            applyBallTrailTheme(currentVisualTheme)
        }
        let opacity = currentVisualTheme.ballTrailOpacity
            * (1 + GameConfig.ballTrailBoostOpacityGain * boostProgress)

        for (index, ghost) in ballTrailGhosts.enumerated() {
            let number = index + 1
            guard number <= count,
                  let position = ballTrailHistory.position(ago: Double(number) * GameConfig.ballTrailGhostInterval)
            else {
                ghost.isHidden = true
                continue
            }
            let fade = BallTrailHistory.fade(forGhost: number, of: count)
            ghost.position = position
            ghost.alpha = min(1, opacity * fade)
            ghost.setScale(0.45 + 0.55 * fade)
            ghost.isHidden = false
        }
    }

    /// Hides the afterimages and forgets the trail, so the next one starts
    /// from wherever the ball is then.
    func clearBallTrail() {
        ballTrailHistory.clear()
        ballTrailGhosts.forEach { $0.isHidden = true }
    }

    /// The ball's current speed relative to an unboosted serve at the 1.0x
    /// speed setting on this court.
    var ballSpeedRatio: CGFloat {
        let reference = GameConfig.baseBallSpeed * courtSpeedScale
        guard reference > 0 else { return 1 }
        return hypot(ballVelocity.dx, ballVelocity.dy) * ballSpeedMultiplier / reference
    }
}
