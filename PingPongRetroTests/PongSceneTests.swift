//
//  PongSceneTests.swift
//  PingPongRetroTests
//
//  Frame-by-frame tests of `PongScene` for replay interruption and for fast
//  balls that must not pass through a paddle.
//

import Foundation
import SpriteKit
import Testing
@testable import PingPongRetro

@MainActor
struct PongSceneTests {
    /// Builds a landscape-phone-sized scene without presenting it, so the test
    /// drives `update(_:)` itself and no display link runs alongside it.
    /// The state is returned too: the scene only holds it weakly.
    private func makeLiveScene(mode: GameMode = .onePlayer) -> (scene: PongScene, state: GameState) {
        let suite = UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let state = GameState(defaults: defaults, syncsToCloud: false)
        state.isSoundEnabled = false

        let scene = PongScene(gameState: state)
        scene.size = CGSize(width: 852, height: 393)
        scene.didMove(to: SKView(frame: CGRect(origin: .zero, size: scene.size)))

        state.completeLoading()
        state.startMatch(mode: mode)
        // Start well past zero so the paddle-hit cooldown never blocks a test hit.
        scene.update(10)
        // Skip the pause before the opening serve, so tests can move the ball
        // right away. The serve tests start their own pause.
        scene.serveHoldRemaining = 0
        scene.stopServeBlink()
        return (scene, state)
    }

    /// Advances the scene by `count` frames of 1/60 s after `start`.
    private func runFrames(_ scene: PongScene, count: Int, from start: TimeInterval) {
        for frame in 1 ... count {
            scene.update(start + Double(frame) / 60)
        }
    }

    @Test func finishedReplayResumesPlay() {
        let (scene, state) = makeLiveScene()
        runFrames(scene, count: 3, from: 10)
        scene.finalizePoint(for: .playerOne)
        #expect(state.canReplayLastPoint)

        scene.startLastPointReplay()
        #expect(state.gamePhase == .replaying)
        runFrames(scene, count: 10, from: 11)

        #expect(state.gamePhase == .playing)
        #expect(state.latestHighlightText == nil)
    }

    @Test func newMatchDuringReplayStaysInTheMenu() {
        let (scene, state) = makeLiveScene()
        runFrames(scene, count: 3, from: 10)
        scene.finalizePoint(for: .playerOne)
        scene.startLastPointReplay()
        runFrames(scene, count: 1, from: 11)

        state.resetToMenu()
        runFrames(scene, count: 10, from: 12)

        #expect(state.gamePhase == .modeSelection)
        #expect(!scene.isReplayingLastPoint)
    }

    @Test func fastBallCannotSkipThroughThePlayerPaddle() throws {
        let (scene, state) = makeLiveScene(mode: .twoPlayers)
        let paddle = try #require(scene.playerPaddle)
        scene.ball.position = CGPoint(x: paddle.position.x - 60, y: paddle.position.y)
        // 150 pt in one clamped 1/20 s frame: from in front of the paddle to
        // past the goal line, without ever ending a frame on the paddle.
        scene.ballVelocity = CGVector(dx: 3_000, dy: 0)

        scene.update(10 + 1.0 / 20.0)

        #expect(scene.ballVelocity.dx < 0)
        #expect(scene.ball.position.x < paddle.position.x)
        #expect(state.opponentScore == 0)
    }

    @Test func endlessPutsAWallAlongTheLeftSide() {
        let (scene, state) = makeLiveScene(mode: .endless)
        scene.update(10 + 1.0 / 60.0)

        #expect(scene.opponentPaddleHeight == scene.playfield.height)
        #expect(state.gamePhase == .playing)
    }

    #if os(macOS)
    @Test func macCourtEndsBelowTheToolbarAndAboveTheWindowCorners() throws {
        let (scene, _) = makeLiveScene(mode: .onePlayer)
        let insets = GameConfig.macPlayfieldInsets
        #expect(scene.playfield.maxY == scene.frame.maxY - insets.top)
        #expect(scene.playfield.minY == scene.frame.minY + insets.bottom)

        // A paddle pushed past either edge stops inside the court.
        let paddle = try #require(scene.playerPaddle)
        paddle.position.y = scene.frame.maxY
        scene.clampPaddlesToBounds()
        #expect(paddle.position.y + scene.playerPaddleHeight / 2 <= scene.playfield.maxY + 0.5)
        paddle.position.y = scene.frame.minY
        scene.clampPaddlesToBounds()
        #expect(paddle.position.y - scene.playerPaddleHeight / 2 >= scene.playfield.minY - 0.5)
    }
    #endif

    @Test func onlyThePlayersReturnsCountInEndless() throws {
        let (scene, state) = makeLiveScene(mode: .endless)
        scene.update(10 + 1.0 / 60.0)
        let wall = try #require(scene.opponentPaddle)
        let paddle = try #require(scene.playerPaddle)

        // The wall plays the ball back without counting.
        scene.ball.position = CGPoint(x: wall.position.x + 30, y: scene.size.height * 0.8)
        scene.ballVelocity = CGVector(dx: -600, dy: 0)
        scene.update(11)
        #expect(scene.ballVelocity.dx > 0)
        #expect(state.playerScore == 0)

        // The player's return counts.
        scene.ball.position = CGPoint(x: paddle.position.x - 30, y: paddle.position.y)
        scene.ballVelocity = CGVector(dx: 600, dy: 0)
        scene.update(12)
        #expect(scene.ballVelocity.dx < 0)
        #expect(state.playerScore == 1)
    }

    @Test func missingTheBallEndsTheEndlessRun() {
        let (scene, state) = makeLiveScene(mode: .endless)
        scene.update(10 + 1.0 / 60.0)

        scene.ball.position = CGPoint(x: scene.size.width + 40, y: scene.size.height / 2)
        scene.ballVelocity = CGVector(dx: 600, dy: 0)
        scene.update(11)

        #expect(state.gamePhase.isWinner)
        #expect(state.lastEndlessRun != nil)
    }

    @Test func anotherEndlessRunStartsAtCenterCourt() {
        let (scene, state) = makeLiveScene(mode: .endless)
        scene.update(10 + 1.0 / 60.0)
        scene.ball.position = CGPoint(x: scene.size.width + 40, y: scene.size.height / 2)
        scene.ballVelocity = CGVector(dx: 600, dy: 0)
        scene.update(11)
        #expect(state.gamePhase.isWinner)
        // The winner screen shows for a few frames.
        runFrames(scene, count: 5, from: 11)

        state.playAgain()
        runFrames(scene, count: 30, from: 12)

        #expect(state.gamePhase == .playing)
        #expect(abs(scene.ball.position.x - scene.size.width / 2) < 1)
    }

    @Test func paddleStaysOnItsBaselineWithoutFreeMovement() {
        let (scene, _) = makeLiveScene()
        let baseline = scene.playerPaddle.position.x
        scene.movePaddle(.playerOne, to: CGPoint(x: scene.frame.midX, y: scene.frame.midY))
        #expect(scene.playerPaddle.position.x == baseline)
    }

    @Test func freeMovementStopsShortOfTheNet() {
        let (scene, state) = makeLiveScene(mode: .twoPlayers)
        state.isFreeMovementEnabled = true
        scene.movePaddle(.playerOne, to: CGPoint(x: scene.frame.midX, y: scene.frame.midY))
        scene.movePaddle(.playerTwo, to: CGPoint(x: scene.frame.midX, y: scene.frame.midY))

        let clearance = scene.frame.width * PaddleZone.netClearanceFraction
        #expect(scene.playerPaddle.position.x >= scene.frame.midX + clearance)
        #expect(scene.opponentPaddle.position.x <= scene.frame.midX - clearance)
        // SpriteKit stores positions as Float, so allow for rounding.
        let limit = scene.paddleXRange(for: .playerOne).lowerBound
        #expect(abs(scene.playerPaddle.position.x - limit) < 0.001)
    }

    @Test func paddlesReturnToTheirBaselineAtTheNextServe() {
        let (scene, state) = makeLiveScene()
        state.isFreeMovementEnabled = true
        let baseline = scene.playerPaddle.position.x
        scene.movePaddle(.playerOne, by: CGVector(dx: -150, dy: 0))
        #expect(scene.playerPaddle.position.x < baseline)

        scene.resetBall()
        #expect(scene.playerPaddle.position.x == baseline)
    }

    @Test func paddlePushedOntoTheBallReturnsIt() throws {
        let (scene, state) = makeLiveScene(mode: .twoPlayers)
        state.isFreeMovementEnabled = true
        let paddle = try #require(scene.playerPaddle)
        // A slow ball the paddle is pushed onto, right before the frame runs.
        let target = scene.paddleXRange(for: .playerOne).lowerBound
        scene.ball.position = CGPoint(x: target - 12, y: paddle.position.y)
        scene.ballVelocity = CGVector(dx: 30, dy: 0)
        scene.movePaddle(.playerOne, to: CGPoint(x: target, y: paddle.position.y))

        scene.update(10 + 1.0 / 60.0)

        #expect(scene.ballVelocity.dx < 0)
        #expect(scene.ball.position.x < paddle.position.x)
    }

    @Test func computerStaysOnItsBaselineWithoutFreeMovement() {
        let (scene, _) = makeLiveScene()
        let baseline = scene.opponentPaddle.position.x
        scene.ball.position = CGPoint(x: scene.frame.midX, y: scene.frame.midY)
        scene.ballVelocity = CGVector(dx: 200, dy: 0)
        runFrames(scene, count: 20, from: 10)
        #expect(scene.opponentPaddle.position.x == baseline)
    }

    @Test func computerMovesTowardTheNetWhileTheBallTravelsAway() {
        let (scene, state) = makeLiveScene()
        state.isFreeMovementEnabled = true
        state.difficulty = .hard
        state.aiStyle = .aggressive
        let baseline = scene.opponentPaddle.position.x
        scene.ball.position = CGPoint(x: scene.frame.midX, y: scene.frame.midY)
        scene.ballVelocity = CGVector(dx: 200, dy: 0)
        runFrames(scene, count: 20, from: 10)

        #expect(scene.opponentPaddle.position.x > baseline)
        #expect(scene.opponentPaddle.position.x <= scene.paddleXRange(for: .playerTwo).upperBound)
    }

    @Test func ballWaitsAtCenterCourtBeforeTheServe() {
        let (scene, state) = makeLiveScene()
        scene.resetBall()
        let center = scene.ball.position

        // Half a second in, the ball still waits.
        runFrames(scene, count: 30, from: 10)
        #expect(scene.ball.position == center)

        // Past the pause, it's on its way.
        runFrames(scene, count: 30, from: 10.5)
        #expect(scene.ball.position != center)
        #expect(scene.ball.alpha == 1)
        // Keeps the weakly held state alive through the frames above.
        #expect(state.gamePhase == .playing)
    }

    @Test func ballBlinksDuringTheServePause() {
        let (scene, state) = makeLiveScene()
        scene.resetBall()
        runFrames(scene, count: 1, from: 10)
        #expect(scene.ball.action(forKey: "serveBlink") != nil)
        // Keeps the weakly held state alive through the frames above.
        #expect(state.gamePhase == .playing)
    }

    @Test func reduceMotionDimsTheBallInsteadOfBlinking() {
        let (scene, state) = makeLiveScene()
        scene.reducesMotion = true
        scene.resetBall()
        runFrames(scene, count: 1, from: 10)
        #expect(scene.ball.action(forKey: "serveBlink") == nil)
        #expect(scene.ball.alpha == GameConfig.serveHoldBallAlpha)
        // Keeps the weakly held state alive through the frames above.
        #expect(state.gamePhase == .playing)
    }

    @Test func reduceMotionSkipsHitParticles() {
        let (scene, _) = makeLiveScene()
        let emitters = { scene.children.filter { $0 is SKEmitterNode }.count }
        let before = emitters()

        scene.reducesMotion = true
        scene.createPaddleHitEffect(at: .zero, color: .white)
        #expect(emitters() == before)

        scene.reducesMotion = false
        scene.createPaddleHitEffect(at: .zero, color: .white)
        #expect(emitters() == before + 1)
    }
}
