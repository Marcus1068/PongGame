//
//  SpinSceneTests.swift
//  PingPongRetroTests
//
//  Tests that the scene turns paddle strokes into spin, curves the ball with
//  it, and takes it away again at the walls and the serve.
//

import Foundation
import SpriteKit
import Testing
@testable import PingPongRetro

/// Records what the scene and the state report for the onboarding tips.
@MainActor
final class RecordingOnboarding: OnboardingEventReporting {
    var finishedMatches = 0
    var spinShots = 0
    var collectedPowerUps = 0

    func matchDidFinish() { finishedMatches += 1 }
    func playerDidMakeSpinShot() { spinShots += 1 }
    func playerDidCollectPowerUp() { collectedPowerUps += 1 }
}

@MainActor
struct SpinSceneTests {
    /// A live landscape-phone scene that reports to `onboarding`. The state
    /// is returned too, since the scene only holds it weakly.
    private func makeScene(
        mode: GameMode = .onePlayer,
        difficulty: Difficulty = .medium,
        onboarding: RecordingOnboarding = RecordingOnboarding()
    ) -> (scene: PongScene, state: GameState) {
        let (state, _) = TestStates.state()
        state.isSoundEnabled = false
        state.difficulty = difficulty
        state.onboardingReporter = onboarding
        let scene = PongScene(gameState: state)
        scene.size = CGSize(width: 852, height: 393)
        scene.didMove(to: SKView(frame: CGRect(origin: .zero, size: scene.size)))
        state.completeLoading()
        state.startMatch(mode: mode)
        scene.update(10)
        scene.serveHoldRemaining = 0
        scene.stopServeBlink()
        return (scene, state)
    }

    /// Moves `side`'s paddle by `step` points per frame for a few frames, as
    /// a stroke would.
    private func stroke(_ scene: PongScene, side: WinnerSide, step: CGFloat) {
        let paddle: SKShapeNode = side == .playerOne ? scene.playerPaddle : scene.opponentPaddle
        paddle.position.y = scene.frame.midY - step * 5
        scene.recordPaddlePositions()
        for _ in 0 ..< 10 {
            paddle.position.y += step
            scene.trackPaddleMotion(deltaTime: 1.0 / 60)
            scene.recordPaddlePositions()
        }
    }

    /// Lets `side`'s paddle return the ball.
    private func hit(_ scene: PongScene, side: WinnerSide) {
        let isPlayer = side == .playerOne
        let paddle: SKShapeNode = isPlayer ? scene.playerPaddle : scene.opponentPaddle
        scene.ball.position = paddle.position
        scene.handlePaddleCollision(
            with: side,
            paddle: paddle,
            paddleHeight: isPlayer ? scene.playerPaddleHeight : scene.opponentPaddleHeight,
            paddleColor: .cyan
        )
    }

    @Test func aQuickUpwardStrokeCurvesTheBallUp() {
        let onboarding = RecordingOnboarding()
        let (scene, state) = makeScene(onboarding: onboarding)
        stroke(scene, side: .playerOne, step: 8)
        hit(scene, side: .playerOne)
        #expect(scene.ballSpin > BallSpin.spinShotThreshold)
        #expect(onboarding.spinShots == 1)

        let before = scene.ballVelocity.dy
        scene.applyBallSpin(ballTime: 0.2)
        #expect(scene.ballVelocity.dy > before)
        #expect(scene.gameState === state)
    }

    @Test func aDownwardStrokeCurvesTheBallDown() {
        let (scene, state) = makeScene()
        stroke(scene, side: .playerOne, step: -8)
        hit(scene, side: .playerOne)
        #expect(scene.ballSpin < -BallSpin.spinShotThreshold)
        #expect(scene.gameState === state)
    }

    @Test func aStillPaddlePlaysTheBallStraight() {
        let onboarding = RecordingOnboarding()
        let (scene, state) = makeScene(onboarding: onboarding)
        stroke(scene, side: .playerOne, step: 0)
        hit(scene, side: .playerOne)
        #expect(scene.ballSpin == 0)
        #expect(onboarding.spinShots == 0)
        #expect(scene.gameState === state)
    }

    @Test func theComputerSpinsOnlyAsMuchAsItsLevelAllows() {
        let (easy, easyState) = makeScene(difficulty: .easy)
        stroke(easy, side: .playerTwo, step: 8)
        hit(easy, side: .playerTwo)
        #expect(easy.ballSpin == 0)

        let onboarding = RecordingOnboarding()
        let (hard, hardState) = makeScene(difficulty: .hard, onboarding: onboarding)
        stroke(hard, side: .playerTwo, step: 8)
        hit(hard, side: .playerTwo)
        #expect(hard.ballSpin > 0)
        #expect(hard.ballSpin <= Difficulty.hard.spinShare)
        // The computer's spin is no lesson learned by the player.
        #expect(onboarding.spinShots == 0)
        #expect(easy.gameState === easyState)
        #expect(hard.gameState === hardState)
    }

    @Test func theSecondPlayerSpinsLikeTheFirst() {
        let onboarding = RecordingOnboarding()
        let (scene, state) = makeScene(mode: .twoPlayers, onboarding: onboarding)
        stroke(scene, side: .playerTwo, step: 8)
        hit(scene, side: .playerTwo)
        #expect(scene.ballSpin > BallSpin.spinShotThreshold)
        #expect(onboarding.spinShots == 1)
        #expect(scene.gameState === state)
    }

    @Test func theEndlessWallPutsNoSpinOnTheBall() {
        let (scene, state) = makeScene(mode: .endless)
        #expect(scene.spinForReturn(by: .playerTwo) == 0)
        #expect(scene.gameState === state)
    }

    @Test func aWallTakesTheSpinOff() {
        let (scene, state) = makeScene()
        scene.ball.position = CGPoint(x: scene.frame.midX, y: scene.frame.maxY - scene.ballRadius - 1)
        scene.ballVelocity = CGVector(dx: 300, dy: 200)
        scene.ballSpin = 0.8
        scene.updateBallPosition(deltaTime: 1.0 / 60)
        #expect(scene.ballSpin == 0)
        #expect(scene.ballVelocity.dy < 0)
        #expect(scene.gameState === state)
    }

    @Test func everyServeStartsWithoutSpin() {
        let (scene, state) = makeScene()
        scene.ballSpin = 1
        stroke(scene, side: .playerOne, step: 8)
        scene.resetBall()
        #expect(scene.ballSpin == 0)
        #expect(scene.playerPaddleMotion.verticalSpeed == 0)
        #expect(scene.gameState === state)
    }

    @Test func theBallCurvesDuringPlay() {
        let (scene, state) = makeScene()
        scene.ball.position = CGPoint(x: scene.frame.midX, y: scene.frame.midY)
        scene.ballVelocity = CGVector(dx: -300, dy: 0)
        scene.ballSpin = 1
        for frame in 1 ... 20 {
            scene.update(10 + Double(frame) / 60)
        }
        #expect(scene.ball.position.y > scene.frame.midY + 1)
        #expect(scene.gameState === state)
    }
}
