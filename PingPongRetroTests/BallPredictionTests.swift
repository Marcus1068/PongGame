//
//  BallPredictionTests.swift
//  PingPongRetroTests
//
//  Unit tests for predicting where the ball crosses a line, walls included.
//

import CoreGraphics
import Testing
@testable import PingPongRetro

@MainActor
struct BallPredictionTests {
    /// A 900×400 court; with a radius of 10 the ball's center stays in 10...390.
    private let court = CGRect(x: 0, y: 0, width: 900, height: 400)

    private func height(from ball: CGPoint, velocity: CGVector, line: CGFloat = 100) -> CGFloat? {
        BallPrediction.height(atLine: line, from: ball, velocity: velocity, court: court, ballRadius: 10)
    }

    @Test func straightShotArrivesAtItsOwnHeight() throws {
        let arrival = try #require(height(from: CGPoint(x: 500, y: 150), velocity: CGVector(dx: -400, dy: 0)))
        #expect(abs(arrival - 150) < 0.001)
    }

    @Test func timeToReachFollowsTheHorizontalSpeed() throws {
        let time = try #require(
            BallPrediction.time(toReach: 100, from: CGPoint(x: 500, y: 0), velocity: CGVector(dx: -400, dy: 0))
        )
        #expect(abs(time - 1) < 0.001)
    }

    @Test func ballMovingAwayHasNoArrival() {
        #expect(height(from: CGPoint(x: 500, y: 150), velocity: CGVector(dx: 400, dy: 0)) == nil)
        #expect(height(from: CGPoint(x: 500, y: 150), velocity: CGVector(dx: 0, dy: 300)) == nil)
    }

    @Test func ballBouncesOffTheTopWall() throws {
        // One second to the line: 300 up from 290 would reach 590, which
        // folds back at 390 to 190.
        let arrival = try #require(height(from: CGPoint(x: 500, y: 290), velocity: CGVector(dx: -400, dy: 300)))
        #expect(abs(arrival - 190) < 0.001)
    }

    @Test func ballBouncesOffTheBottomWall() throws {
        // 300 down from 110 would reach -190, which folds back at 10 to 210.
        let arrival = try #require(height(from: CGPoint(x: 500, y: 110), velocity: CGVector(dx: -400, dy: -300)))
        #expect(abs(arrival - 210) < 0.001)
    }

    @Test func ballBouncesOffBothWalls() throws {
        // 1000 up from 200: 190 to the top, 380 down to the bottom, 430 left
        // over goes back up 380 and then 50 down from the top: 340.
        let arrival = try #require(height(from: CGPoint(x: 500, y: 200), velocity: CGVector(dx: -400, dy: 1000)))
        #expect(abs(arrival - 340) < 0.001)
    }
}
