//
//  PaddleCollisionTests.swift
//  PingPongRetroTests
//
//  Unit tests for the swept ball-versus-paddle test, including fast balls
//  that would jump over a paddle between two frames.
//

import CoreGraphics
import Testing
@testable import PingPongRetro

@MainActor
struct PaddleCollisionTests {
    /// A 20×100 paddle whose front face is at x = 790, centered on y = 200.
    private let paddle = CGRect(x: 790, y: 150, width: 20, height: 100)

    /// Runs the swept test for a ball of radius 10 moving between two points.
    private func contact(from start: CGPoint, to end: CGPoint) -> CGPoint? {
        PaddleCollision.contactPoint(from: start, to: end, ballRadius: 10, paddleFrame: paddle)
    }

    @Test func ballEndingOnThePaddleHits() {
        #expect(contact(from: CGPoint(x: 760, y: 200), to: CGPoint(x: 785, y: 200)) != nil)
    }

    @Test func fastBallThatJumpsOverThePaddleStillHits() {
        // Neither end point overlaps the paddle, but the path goes through it.
        #expect(contact(from: CGPoint(x: 740, y: 200), to: CGPoint(x: 860, y: 200)) != nil)
    }

    @Test func contactIsWhereTheBallFirstTouchesTheFace() throws {
        let point = try #require(contact(from: CGPoint(x: 740, y: 160), to: CGPoint(x: 860, y: 220)))
        // The ball's edge meets the face at x = 790 when its center is at 780,
        // which is a third of the way along the path.
        #expect(abs(point.x - 780) < 0.001)
        #expect(abs(point.y - 180) < 0.001)
    }

    @Test func fastBallPassingAboveThePaddleMisses() {
        #expect(contact(from: CGPoint(x: 740, y: 300), to: CGPoint(x: 860, y: 300)) == nil)
    }

    @Test func ballStoppingShortOfThePaddleMisses() {
        #expect(contact(from: CGPoint(x: 700, y: 200), to: CGPoint(x: 770, y: 200)) == nil)
    }

    @Test func purelyVerticalMovementOutsideThePaddleMisses() {
        #expect(contact(from: CGPoint(x: 700, y: 100), to: CGPoint(x: 700, y: 300)) == nil)
    }
}
