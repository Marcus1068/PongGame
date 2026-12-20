// PongScene+PaddleZone.swift
//
// Keeps each paddle in its own part of the court. Without free movement a
// paddle stays on its baseline; with it, the paddle may also move toward the
// net, up to the safety distance `PaddleZone` keeps clear.

import SpriteKit

extension PongScene {
    /// The court's current layout across its width.
    var paddleZone: PaddleZone {
        PaddleZone(court: frame, edgeInsets: appliedPaddleInsets, paddleWidth: basePaddleWidth, fold: appliedFoldRange)
    }

    /// The x positions `side`'s paddle may use right now.
    func paddleXRange(for side: WinnerSide) -> ClosedRange<CGFloat> {
        paddleZone.range(for: side, allowsAdvance: gameState?.isFreeMovementEnabled ?? false)
    }

    /// Moves both paddles back to their baselines, as at every serve.
    func returnPaddlesToBaseline() {
        guard playerPaddle != nil, opponentPaddle != nil else { return }
        let zone = paddleZone
        playerPaddle.position.x = zone.baseline(for: .playerOne)
        opponentPaddle.position.x = zone.baseline(for: .playerTwo)
        recordPaddlePositions()
    }

    /// Remembers where the paddles are, as the start of the next frame's
    /// collision test.
    func recordPaddlePositions() {
        playerPaddleLastPosition = playerPaddle.position
        opponentPaddleLastPosition = opponentPaddle.position
    }

    /// Moves `side`'s paddle by `offset`, then keeps it on the court and in
    /// its zone. Sideways movement has no effect while free movement is off.
    func movePaddle(_ side: WinnerSide, by offset: CGVector) {
        let paddle: SKShapeNode = side == .playerOne ? playerPaddle : opponentPaddle
        paddle.position.x += offset.dx
        paddle.position.y += offset.dy
        clampPaddlesToBounds()
    }

    /// Moves `side`'s paddle straight to `location`, as a finger or the mouse
    /// does, within the court and its zone.
    func movePaddle(_ side: WinnerSide, to location: CGPoint) {
        let paddle: SKShapeNode = side == .playerOne ? playerPaddle : opponentPaddle
        paddle.position = location
        clampPaddlesToBounds()
    }
}
