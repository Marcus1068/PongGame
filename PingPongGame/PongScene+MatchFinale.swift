// PongScene+MatchFinale.swift
//
// Adds tension to match points: a MATCH POINT banner at the serve, and once
// the deciding ball can no longer be returned, it sails over the line in
// slow motion while the view zooms in a little. Reduce Motion keeps the slow
// motion but skips the zoom.

import SpriteKit

extension PongScene {
    /// How fast the deciding ball moves once it can't be returned, as a share
    /// of its normal speed.
    static let finaleTimeScale: CGFloat = 0.35
    /// Camera scale at the height of the zoom; below 1 zooms in.
    static let finaleZoomScale: CGFloat = 0.9
    /// Seconds the zoom takes to settle.
    static let finaleZoomDuration: TimeInterval = 0.35
    /// How long the match point banner stays fully visible, long enough to
    /// read before the serve.
    static let matchPointBannerHold: TimeInterval = 1.4

    /// How fast the ball's clock runs this frame: slowed during the finale.
    var ballTimeScale: CGFloat {
        isMatchFinale ? Self.finaleTimeScale : 1
    }

    /// Shows the MATCH POINT banner when the coming serve can decide the match.
    func showMatchPointBannerIfNeeded() {
        guard gameState?.matchPointSides.isEmpty == false else { return }
        showCourtBanner(String(localized: .matchPointBanner), hold: Self.matchPointBannerHold)
    }

    /// Starts the finale once the ball is past the last spot the defending
    /// paddle could reach and the point it brings wins the match.
    func updateMatchFinale() {
        guard !isMatchFinale,
              let scorer = certainScorer(),
              gameState?.matchPointSides.contains(scorer) == true
        else { return }
        beginMatchFinale()
    }

    /// The side that is sure to win the current point: the ball has passed
    /// behind the defender's baseline, where no paddle can get in front of it.
    func certainScorer() -> WinnerSide? {
        let zone = paddleZone
        let clearance = basePaddleWidth / 2 + ballRadius
        if ballVelocity.dx > 0, ball.position.x > zone.baseline(for: .playerOne) + clearance {
            return .playerTwo
        }
        if ballVelocity.dx < 0, ball.position.x < zone.baseline(for: .playerTwo) - clearance {
            return .playerOne
        }
        return nil
    }

    /// Slows the ball and, unless Reduce Motion is on, zooms toward it.
    func beginMatchFinale() {
        isMatchFinale = true
        guard !reducesMotion else { return }

        let center = CGPoint(x: frame.midX, y: frame.midY)
        finaleCamera.removeAllActions()
        finaleCamera.position = center
        finaleCamera.setScale(1)
        if finaleCamera.parent == nil {
            addChild(finaleCamera)
        }
        camera = finaleCamera

        // Lean toward the ball, but only as far as the zoomed view stays on
        // the court, so nothing outside it comes into view.
        let reach = CGSize(
            width: frame.width / 2 * (1 - Self.finaleZoomScale),
            height: frame.height / 2 * (1 - Self.finaleZoomScale)
        )
        let target = CGPoint(
            x: center.x + min(max(ball.position.x - center.x, -reach.width), reach.width),
            y: center.y + min(max(ball.position.y - center.y, -reach.height), reach.height)
        )
        let zoom = SKAction.group([
            .scale(to: Self.finaleZoomScale, duration: Self.finaleZoomDuration),
            .move(to: target, duration: Self.finaleZoomDuration)
        ])
        zoom.timingMode = .easeOut
        finaleCamera.run(zoom)
    }

    /// Returns to normal speed and the full view.
    func endMatchFinale() {
        isMatchFinale = false
        finaleCamera.removeAllActions()
        finaleCamera.setScale(1)
        camera = nil
    }
}
