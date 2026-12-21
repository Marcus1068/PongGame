// PongScene+Serve.swift
//
// Holds the ball at center court for a moment before each serve, blinking so
// both players can find it again after a point.

import SpriteKit

extension PongScene {
    private static let serveBlinkActionKey = "serveBlink"

    /// Starts the pause before a serve. The blink starts once play runs, so
    /// the ball doesn't blink behind the start screen.
    func beginServeHold() {
        serveHoldRemaining = GameConfig.servePauseDuration
        stopServeBlink()
    }

    /// Counts the serve pause down by one frame. Returns `true` while the ball
    /// should stay where it is.
    func advanceServeHold(by deltaTime: TimeInterval) -> Bool {
        guard serveHoldRemaining > 0 else { return false }
        showServeBlink()
        serveHoldRemaining = max(0, serveHoldRemaining - deltaTime)
        if serveHoldRemaining == 0 {
            stopServeBlink()
        }
        return true
    }

    /// Ends the blink and shows the ball fully again.
    func stopServeBlink() {
        ball.removeAction(forKey: Self.serveBlinkActionKey)
        ball.alpha = 1
    }

    /// Blinks the ball, or with Reduce Motion dims it instead.
    private func showServeBlink() {
        if reducesMotion {
            ball.removeAction(forKey: Self.serveBlinkActionKey)
            ball.alpha = GameConfig.serveHoldBallAlpha
            return
        }
        guard ball.action(forKey: Self.serveBlinkActionKey) == nil else { return }
        let blink = SKAction.sequence([
            .fadeAlpha(to: 0.3, duration: 0.2),
            .fadeAlpha(to: 1, duration: 0.2)
        ])
        ball.run(.repeatForever(blink), withKey: Self.serveBlinkActionKey)
    }
}
