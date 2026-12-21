// PongScene+Endless.swift
//
// The court of the Endless mode: the computer's paddle becomes a wall along
// the whole left side, so every ball comes straight back to the player.

import SpriteKit

extension PongScene {
    /// The left paddle's height without power-ups: the whole court in
    /// Endless, where it serves as the wall, and a normal paddle otherwise.
    var restingOpponentPaddleHeight: CGFloat {
        isEndlessCourt ? max(playfield.height, basePaddleHeight) : basePaddleHeight
    }

    /// Whether an Endless run is on court. The start screen behind the menu
    /// always shows the normal court.
    var isEndlessCourt: Bool {
        guard let gameState else { return false }
        return gameState.gameMode == .endless && gameState.hasStarted
    }

    /// Puts up or takes down the wall when the court doesn't match the mode,
    /// for example when the scene joins a run that has already started.
    func applyOpponentPaddleShapeIfNeeded() {
        let showsWall = playfield.height > 0 && opponentPaddleHeight >= playfield.height
        if showsWall != isEndlessCourt {
            applyOpponentPaddleShape()
        }
    }

    /// Turns the left paddle into the wall or back into a paddle after the
    /// mode or the court size changed.
    func applyOpponentPaddleShape() {
        guard opponentPaddle != nil else { return }
        opponentPaddleHeight = restingOpponentPaddleHeight
        updatePaddle(opponentPaddle, height: opponentPaddleHeight, color: currentVisualTheme.sceneOpponentColor)
        opponentPaddle.position.y = playfield.midY
        clampPaddlesToBounds()
        recordPaddlePositions()
    }
}
