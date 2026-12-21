// PongScene+Spin.swift
//
// Lets a paddle put spin on the ball: moving it up or down as it hits makes
// the ball curve that way. The math lives in BallSpin.swift and
// PaddleMotion.swift; this file feeds it from the scene.

import SpriteKit

extension PongScene {
    /// Measures how far each paddle moved up or down since the last frame,
    /// before the collision test decides whether one of them hit the ball.
    func trackPaddleMotion(deltaTime: CGFloat) {
        let height = playfield.height
        playerPaddleMotion.record(
            verticalDistance: playerPaddle.position.y - playerPaddleLastPosition.y,
            deltaTime: deltaTime,
            courtHeight: height
        )
        opponentPaddleMotion.record(
            verticalDistance: opponentPaddle.position.y - opponentPaddleLastPosition.y,
            deltaTime: deltaTime,
            courtHeight: height
        )
    }

    /// Curves the ball by its spin over `ballTime` seconds of ball time.
    func applyBallSpin(ballTime: CGFloat) {
        BallSpin.advance(
            velocity: &ballVelocity,
            spin: &ballSpin,
            baseSpeed: scaledBaseBallSpeed,
            ballTime: ballTime
        )
    }

    /// Gives the ball the spin of `side`'s return, replacing whatever spin it
    /// arrived with, and tells the game when a player made a spin shot.
    func applyReturnSpin(by side: WinnerSide) {
        ballSpin = spinForReturn(by: side)
        if abs(ballSpin) >= BallSpin.spinShotThreshold, isPlayedByPerson(side) {
            gameState?.registerSpinShot()
        }
    }

    /// The spin `side`'s paddle puts on the ball right now: none from the
    /// Endless wall, and only part of it from the computer, depending on the
    /// difficulty.
    func spinForReturn(by side: WinnerSide) -> CGFloat {
        guard let gameState else { return 0 }
        let motion = side == .playerOne ? playerPaddleMotion : opponentPaddleMotion
        let spin = BallSpin.spin(forPaddleSpeed: motion.verticalSpeed, courtHeight: playfield.height)
        guard side == .playerTwo else { return spin }
        switch gameState.gameMode {
        case .twoPlayers: return spin
        case .onePlayer: return spin * gameState.difficulty.spinShare
        case .endless: return 0
        }
    }

    /// Whether a person, not the computer or the Endless wall, plays `side`.
    private func isPlayedByPerson(_ side: WinnerSide) -> Bool {
        side == .playerOne || gameState?.gameMode == .twoPlayers
    }
}
