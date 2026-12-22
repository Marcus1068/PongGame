// GameConfig.swift
//
// Gameplay constants.

import Foundation
import CoreGraphics

/// Tunable gameplay constants shared by the SpriteKit scene and supporting UI.
enum GameConfig {
    static let defaultBallRadius: CGFloat = 10
    /// The Apple TV court is always 1920 × 1080 points and watched from the
    /// couch, so its paddles cover about as much of the court height as on an
    /// iPad (about 15 %), and the ball is larger so it's easy to follow.
    static let televisionPaddleSize = CGSize(width: 26, height: 165)
    static let televisionBallRadius: CGFloat = 14
    static let baseBallSpeed: CGFloat = 420
    /// Court width at which `baseBallSpeed` applies unscaled (a landscape iPhone).
    static let referenceCourtWidth: CGFloat = 852
    /// Limits how far court width may speed up or slow down the ball.
    static let courtSpeedScaleRange: ClosedRange<CGFloat> = 0.8...1.6
    static let maxRallySpeedMultiplier: CGFloat = 2.35
    static let speedBoostStep: CGFloat = 1.10
    static let speedBoostEveryHits = 3
    /// Endless speeds up every this many returns by the player.
    static let endlessBoostEveryReturns = 2
    /// Endless keeps speeding up past the match cap, up to this multiplier.
    static let endlessMaxSpeedMultiplier: CGFloat = 2.8
    /// Steepest angle the Endless wall returns the ball at, as a fraction of
    /// the steepest paddle return.
    static let endlessWallMaxAngle: CGFloat = 0.7
    /// Seconds the ball waits at center court before each serve, so both
    /// players can find it again after a point.
    static let servePauseDuration: TimeInterval = 0.8
    /// Ball opacity during the serve pause when Reduce Motion replaces the blink.
    static let serveHoldBallAlpha: CGFloat = 0.5
    /// Afterimages drawn behind the ball: few at serve speed, more once speed
    /// boosts make the ball hard to follow.
    static let ballTrailGhostCountRange: ClosedRange<Int> = 3...7
    /// Speed, relative to an unboosted serve at 1.0x, at which the trail has
    /// all `ballTrailGhostCountRange.upperBound` afterimages.
    static let ballTrailFullLengthSpeedRatio: CGFloat = 2.2
    /// Seconds between two afterimages. It's a time, not a distance, so the
    /// gaps between them grow with the ball's speed.
    static let ballTrailGhostInterval: TimeInterval = 0.025
    /// How far the trail turns toward its boost color with the first rally
    /// speed boost, so the change is visible right away.
    static let ballTrailFirstBoostProgress: CGFloat = 0.45
    /// Extra opacity of a fully boosted trail, as a share of its normal opacity.
    static let ballTrailBoostOpacityGain: CGFloat = 0.5
    /// Seconds the trail lights up when a rally speed boost sets in.
    static let ballTrailFlashDuration: TimeInterval = 0.3
    /// How far the trail turns toward white at the start of that flash.
    static let ballTrailFlashWhiteness: CGFloat = 0.75
    static let replayFrameLimit = 480
    static let replayPlaybackFramesPerSecond: Double = 60
    static let paddleCollisionCooldown: TimeInterval = 0.08
    static let powerUpSpawnEveryHits = 6
    static let powerUpDuration: TimeInterval = 6
    static let expandedPaddleMultiplier: CGFloat = 1.35
    static let slowMotionMultiplier: CGFloat = 0.82
    static let curveShotStrength: CGFloat = 0.22
    static let leaderboardLimit = 10
    /// Seconds of live play a passing event message stays in the footer.
    static let highlightDuration: TimeInterval = 2.5
    static let defaultPaddleEdgeInset: CGFloat = 40
    static let compactPhonePaddleEdgeInset: CGFloat = 56
    static let phoneSafeAreaPaddlePadding: CGFloat = 16

    #if os(macOS)
    /// How far the Mac court stays from the top and bottom of the window's
    /// content: below the toolbar, which spans the window, and clear of the
    /// rounded corners. The title bar comes on top of this.
    static let macPlayfieldInsets: (top: CGFloat, bottom: CGFloat) = (top: 90, bottom: 16)
    #endif

    /// Factor applied to ball and computer-paddle speed so a ball crosses a wide
    /// court in about the same time as a narrow one.
    static func courtSpeedScale(forWidth width: CGFloat) -> CGFloat {
        guard width > 0 else { return 1 }
        let scale = width / referenceCourtWidth
        return min(max(scale, courtSpeedScaleRange.lowerBound), courtSpeedScaleRange.upperBound)
    }
}
