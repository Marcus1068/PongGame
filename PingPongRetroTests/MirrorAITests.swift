//
//  MirrorAITests.swift
//  PingPongRetroTests
//
//  Unit tests for the "Mirror" computer style: it copies the player's paddle
//  while the ball moves away and follows the ball as it comes closer.
//

import CoreGraphics
import Testing
@testable import PingPongRetro

@MainActor
struct MirrorAITests {
    /// A 900×400 court centered on y = 200. The computer is on the left.
    private let court = CGRect(x: 0, y: 0, width: 900, height: 400)

    private func target(ballX: CGFloat, ballY: CGFloat = 50, speedX: CGFloat, playerY: CGFloat = 300) -> CGFloat {
        MirrorAI.targetY(
            ball: CGPoint(x: ballX, y: ballY),
            ballVelocity: CGVector(dx: speedX, dy: 0),
            playerPaddleY: playerY,
            court: court
        )
    }

    @Test func ballMovingAwayMirrorsThePlayerPaddle() {
        // Player 100 above center, so the computer goes 100 below center.
        #expect(abs(target(ballX: 300, speedX: 400) - 100) < 0.001)
    }

    @Test func ballJustHitByThePlayerStillMirrors() {
        #expect(abs(target(ballX: 900, speedX: -400) - 100) < 0.001)
    }

    @Test func ballApproachingTheComputerIsTrackedFully() {
        // Two thirds of the way across and beyond, only the ball counts.
        #expect(abs(target(ballX: 300, speedX: -400) - 50) < 0.001)
        #expect(abs(target(ballX: 40, speedX: -400) - 50) < 0.001)
    }

    @Test func midwayTheTargetLiesBetweenMirrorAndBall() {
        // A third of the way across: halfway between mirror (100) and ball (50).
        let value = target(ballX: 600, speedX: -400)
        #expect(abs(value - 75) < 0.001)
    }
}
