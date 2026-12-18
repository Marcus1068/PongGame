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

    // MARK: - Moving paddles

    /// Runs the moving-paddle test for the right paddle (20×100) and a ball
    /// of radius 10.
    private func contact(
        ball: (start: CGPoint, end: CGPoint),
        paddle: (start: CGPoint, end: CGPoint),
        faceDirection: CGFloat = -1
    ) -> CGPoint? {
        PaddleCollision.contactPoint(
            ball: ball,
            paddle: paddle,
            paddleSize: CGSize(width: 20, height: 100),
            ballRadius: 10,
            faceDirection: faceDirection
        )
    }

    @Test func paddlePushedOntoAStillBallHitsIt() throws {
        let still = CGPoint(x: 700, y: 200)
        // The paddle jumps from well in front of the ball to past it in one frame.
        let point = try #require(contact(
            ball: (still, still),
            paddle: (CGPoint(x: 830, y: 200), CGPoint(x: 690, y: 200))
        ))
        // The ball ends up just in front of the paddle's face.
        #expect(abs(point.x - 670) < 0.001)
        #expect(abs(point.y - 200) < 0.001)
    }

    @Test func ballAlreadyBehindThePaddleIsNotHit() {
        // The ball's center is past the paddle's middle, heading for the goal.
        #expect(contact(
            ball: (CGPoint(x: 805, y: 200), CGPoint(x: 815, y: 200)),
            paddle: (CGPoint(x: 800, y: 200), CGPoint(x: 800, y: 200))
        ) == nil)
    }

    @Test func leftPaddleFacesTheOtherWay() {
        let paddle = (CGPoint(x: 100, y: 200), CGPoint(x: 100, y: 200))
        // A ball coming from the right hits the left paddle's face...
        #expect(contact(
            ball: (CGPoint(x: 160, y: 200), CGPoint(x: 100, y: 200)),
            paddle: paddle,
            faceDirection: 1
        ) != nil)
        // ...but one already past its middle does not.
        #expect(contact(
            ball: (CGPoint(x: 95, y: 200), CGPoint(x: 80, y: 200)),
            paddle: paddle,
            faceDirection: 1
        ) == nil)
    }
}
