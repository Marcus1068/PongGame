//
//  SpeedBoostSceneTests.swift
//  PingPongRetroTests
//
//  Tests that rally speed boosts light up the ball trail instead of covering
//  the court, and stop once the ball is at top speed.
//

import Foundation
import SpriteKit
import Testing
@testable import PingPongRetro

@MainActor
struct SpeedBoostSceneTests {
    /// A live landscape-phone scene. The state is returned too, since the
    /// scene only holds it weakly.
    private func makeScene(mode: GameMode = .twoPlayers) -> (scene: PongScene, state: GameState) {
        let (state, _) = TestStates.state()
        state.isSoundEnabled = false
        state.isSpeedBoostEnabled = true
        state.enabledPowerUps = []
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

    /// Lets the player's paddle return the ball `count` times.
    private func hit(_ scene: PongScene, count: Int) {
        for _ in 0 ..< count {
            scene.ball.position = scene.playerPaddle.position
            scene.handlePaddleCollision(
                with: .playerOne,
                paddle: scene.playerPaddle,
                paddleHeight: scene.playerPaddleHeight,
                paddleColor: .cyan
            )
        }
    }

    private func labelTexts(in scene: PongScene) -> [String] {
        scene.children.compactMap { ($0 as? SKLabelNode)?.text }
    }

    @Test func aBoostFlashesTheTrailAndPutsNoTextOnTheCourt() {
        let (scene, state) = makeScene()
        let textsBefore = labelTexts(in: scene)
        hit(scene, count: GameConfig.speedBoostEveryHits - 1)
        #expect(scene.ballTrailFlashStrength == 0)

        hit(scene, count: 1)
        #expect(scene.ballTrailFlashStrength == 1)
        #expect(state.currentMatchStats.speedBoostsTriggered == 1)
        #expect(state.latestHighlightText != nil)
        #expect(labelTexts(in: scene) == textsBefore)
    }

    @Test func theFlashFadesAndEndsWithTheTrail() {
        let (scene, state) = makeScene()
        hit(scene, count: GameConfig.speedBoostEveryHits)
        #expect(state.currentMatchStats.speedBoostsTriggered == 1)
        scene.playTime += GameConfig.ballTrailFlashDuration / 2
        #expect(scene.ballTrailFlashStrength > 0)
        #expect(scene.ballTrailFlashStrength < 1)
        scene.playTime += GameConfig.ballTrailFlashDuration
        #expect(scene.ballTrailFlashStrength == 0)

        hit(scene, count: GameConfig.speedBoostEveryHits)
        #expect(state.currentMatchStats.speedBoostsTriggered == 2)
        #expect(scene.ballTrailFlashStrength == 1)
        scene.clearBallTrail()
        #expect(scene.ballTrailFlashStrength == 0)
    }

    @Test func theFlashChangesTheTrailColorOnlyBriefly() {
        let (scene, state) = makeScene()
        withExtendedLifetime(state) {
            hit(scene, count: GameConfig.speedBoostEveryHits)
            scene.updateBallTrail()
            let flashing = scene.ballTrailGhosts[0].fillColor
            scene.playTime += GameConfig.ballTrailFlashDuration
            scene.updateBallTrail()
            #expect(scene.ballTrailGhosts[0].fillColor != flashing)
            #expect(scene.appliedTrailFlash == 0)
        }
    }

    @Test func reduceMotionSkipsTheFlash() {
        let (scene, state) = makeScene()
        scene.reducesMotion = true
        hit(scene, count: GameConfig.speedBoostEveryHits)
        #expect(state.currentMatchStats.speedBoostsTriggered == 1)
        #expect(scene.ballTrailFlashStrength == 0)
    }

    @Test(arguments: [GameMode.twoPlayers, .endless])
    func boostsStopAtTopSpeed(mode: GameMode) {
        let (scene, state) = makeScene(mode: mode)
        hit(scene, count: 60)
        #expect(scene.currentSpeedMultiplier == scene.maxSpeedMultiplier)
        let boosts = state.currentMatchStats.speedBoostsTriggered
        #expect(boosts == (mode == .endless ? 11 : 9))

        hit(scene, count: 12)
        #expect(state.currentMatchStats.speedBoostsTriggered == boosts)
    }
}
