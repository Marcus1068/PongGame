// PongScene+ComputerAdvance.swift
//
// Moves the computer paddle toward and away from the net when free movement
// is on, using `ComputerAdvance` to pick where it should stand.

import SpriteKit

extension PongScene {
    /// Moves the computer paddle sideways toward its chosen position, no
    /// faster than its difficulty allows. Does nothing with free movement off.
    func updateComputerAdvance(deltaTime: CGFloat) {
        guard let gameState, gameState.isFreeMovementEnabled else { return }
        let difficulty = gameState.difficulty

        let playerRange = paddleXRange(for: .playerOne)
        let playerSpan = playerRange.upperBound - playerRange.lowerBound
        let playerShare = playerSpan > 0 ? (playerRange.upperBound - playerPaddle.position.x) / playerSpan : 0

        let multiplier = ballSpeedMultiplier
        let situation = ComputerAdvanceSituation(
            ball: ball.position,
            ballVelocity: CGVector(dx: ballVelocity.dx * multiplier, dy: ballVelocity.dy * multiplier),
            court: frame,
            ballRadius: ballRadius,
            paddle: opponentPaddle.position,
            paddleSize: CGSize(width: basePaddleWidth, height: opponentPaddleHeight),
            verticalSpeed: difficulty.trackingSpeed * courtSpeedScale,
            playerAdvanceShare: playerShare,
            ballSpin: ballSpin,
            baseBallSpeed: scaledBaseBallSpeed,
            ballSpeedMultiplier: multiplier
        )
        let planner = ComputerAdvance(
            zone: paddleXRange(for: .playerTwo),
            difficulty: difficulty,
            style: gameState.aiStyle
        )
        let targetX = planner.targetX(in: situation)

        let maxStep = difficulty.trackingSpeed * difficulty.horizontalSpeedFactor * courtSpeedScale * deltaTime
        opponentPaddle.position.x += clamp(targetX - opponentPaddle.position.x, min: -maxStep, max: maxStep)
    }
}
