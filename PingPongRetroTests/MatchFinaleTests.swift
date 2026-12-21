//
//  MatchFinaleTests.swift
//  PingPongRetroTests
//
//  Tests for the match point banner and the slow-motion finale.
//

import Foundation
import SpriteKit
import Testing
@testable import PingPongRetro

@MainActor
struct MatchFinaleTests {
    /// A live landscape-phone scene at the given score. The state is returned
    /// too, since the scene only holds it weakly.
    private func makeScene(playerScore: Int, opponentScore: Int) -> (scene: PongScene, state: GameState) {
        let (state, _) = TestStates.state()
        state.isSoundEnabled = false
        state.maxScore = 5
        let scene = PongScene(gameState: state)
        scene.size = CGSize(width: 852, height: 393)
        scene.didMove(to: SKView(frame: CGRect(origin: .zero, size: scene.size)))
        state.completeLoading()
        state.startMatch(mode: .onePlayer)
        scene.update(10)
        scene.serveHoldRemaining = 0
        state.playerScore = playerScore
        state.opponentScore = opponentScore
        return (scene, state)
    }

    /// Puts the ball behind the player's baseline, flying out.
    private func sendBallPastThePlayer(_ scene: PongScene) {
        let baseline = scene.paddleZone.baseline(for: .playerOne)
        scene.ball.position = CGPoint(x: baseline + scene.basePaddleWidth + scene.ballRadius, y: scene.frame.midY)
        scene.ballVelocity = CGVector(dx: 400, dy: 0)
    }

    @Test func theDecidingBallSlowsDownAndTheViewZoomsIn() {
        let (scene, state) = makeScene(playerScore: 0, opponentScore: 4)
        sendBallPastThePlayer(scene)
        scene.updateMatchFinale()
        #expect(scene.isMatchFinale)
        #expect(scene.ballTimeScale < 1)
        #expect(scene.camera === scene.finaleCamera)
        #expect(scene.gameState === state)
    }

    @Test func aBallInFrontOfThePaddleIsNoFinale() {
        let (scene, state) = makeScene(playerScore: 0, opponentScore: 4)
        scene.ball.position = CGPoint(x: scene.frame.midX, y: scene.frame.midY)
        scene.ballVelocity = CGVector(dx: 400, dy: 0)
        scene.updateMatchFinale()
        #expect(!scene.isMatchFinale)
        #expect(scene.gameState === state)
    }

    @Test func aPointThatDoesNotDecideTheMatchIsNoFinale() {
        let (scene, state) = makeScene(playerScore: 4, opponentScore: 2)
        // The computer scores, but the player holds the match point.
        sendBallPastThePlayer(scene)
        scene.updateMatchFinale()
        #expect(!scene.isMatchFinale)
        #expect(scene.camera == nil)
        #expect(scene.gameState === state)
    }

    @Test func reduceMotionKeepsTheSlowMotionButSkipsTheZoom() {
        let (scene, state) = makeScene(playerScore: 0, opponentScore: 4)
        scene.reducesMotion = true
        sendBallPastThePlayer(scene)
        scene.updateMatchFinale()
        #expect(scene.isMatchFinale)
        #expect(scene.camera == nil)
        #expect(scene.gameState === state)
    }

    @Test func theNextServeEndsTheFinale() {
        let (scene, state) = makeScene(playerScore: 0, opponentScore: 4)
        sendBallPastThePlayer(scene)
        scene.updateMatchFinale()
        scene.resetBall()
        #expect(!scene.isMatchFinale)
        #expect(scene.camera == nil)
        #expect(scene.ballTimeScale == 1)
        #expect(scene.gameState === state)
    }

    @Test func aMatchPointServeShowsTheBanner() {
        let (scene, state) = makeScene(playerScore: 4, opponentScore: 1)
        let before = scene.children.count
        scene.resetBall()
        #expect(scene.children.count == before + 2)

        state.playerScore = 1
        let calm = scene.children.count
        scene.showMatchPointBannerIfNeeded()
        #expect(scene.children.count == calm)
        #expect(scene.gameState === state)
    }
}
