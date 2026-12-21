//
//  BallSpinTests.swift
//  PingPongRetroTests
//
//  Tests for how paddle movement becomes spin, how spin curves the ball,
//  and how the computer's prediction follows the curve.
//

import CoreGraphics
import Testing
@testable import PingPongRetro

struct BallSpinTests {
    private let courtHeight: CGFloat = 393

    // MARK: - From paddle speed to spin

    @Test func aCalmPaddlePlaysTheBallStraight() {
        let slow = BallSpin.deadZoneSpeed * courtHeight * 0.9
        #expect(BallSpin.spin(forPaddleSpeed: slow, courtHeight: courtHeight) == 0)
        #expect(BallSpin.spin(forPaddleSpeed: -slow, courtHeight: courtHeight) == 0)
        #expect(BallSpin.spin(forPaddleSpeed: 0, courtHeight: courtHeight) == 0)
    }

    @Test func aQuickStrokeGivesFullSpinInItsDirection() {
        let fast = BallSpin.fullSpinSpeed * courtHeight * 1.5
        #expect(BallSpin.spin(forPaddleSpeed: fast, courtHeight: courtHeight) == 1)
        #expect(BallSpin.spin(forPaddleSpeed: -fast, courtHeight: courtHeight) == -1)
    }

    @Test func spinGrowsWithPaddleSpeed() {
        let speeds: [CGFloat] = [0.3, 0.5, 0.7, 0.9].map { $0 * courtHeight }
        let spins = speeds.map { BallSpin.spin(forPaddleSpeed: $0, courtHeight: courtHeight) }
        #expect(spins == spins.sorted())
        #expect(spins.allSatisfy { $0 > 0 && $0 < 1 })
    }

    @Test func spinIsMeasuredInCourtHeightsSoEveryScreenFeelsTheSame() {
        let phone = BallSpin.spin(forPaddleSpeed: 0.6 * 393, courtHeight: 393)
        let television = BallSpin.spin(forPaddleSpeed: 0.6 * 1080, courtHeight: 1080)
        #expect(abs(phone - television) < 0.0001)
    }

    // MARK: - Curving the ball

    @Test func spinCurvesTheBallItsWayAndFades() {
        var velocity = CGVector(dx: 420, dy: 0)
        var spin: CGFloat = 1
        BallSpin.advance(velocity: &velocity, spin: &spin, baseSpeed: 420, ballTime: 0.1)
        #expect(velocity.dy > 0)
        #expect(spin < 1 && spin > 0)
        #expect(velocity.dx == 420)

        var downward = CGVector(dx: -420, dy: 0)
        var backspin: CGFloat = -1
        BallSpin.advance(velocity: &downward, spin: &backspin, baseSpeed: 420, ballTime: 0.1)
        #expect(downward.dy < 0)
    }

    @Test func spinWearsOffCompletely() {
        var velocity = CGVector(dx: 420, dy: 0)
        var spin: CGFloat = 1
        for _ in 0 ..< 600 {
            BallSpin.advance(velocity: &velocity, spin: &spin, baseSpeed: 420, ballTime: 1.0 / 60)
        }
        #expect(spin == 0)
    }

    @Test func spinNeverSendsTheBallNearlyStraightUp() {
        var velocity = CGVector(dx: 300, dy: 300)
        var spin: CGFloat = 1
        for _ in 0 ..< 120 {
            BallSpin.advance(velocity: &velocity, spin: &spin, baseSpeed: 420, ballTime: 1.0 / 60)
        }
        #expect(velocity.dy <= 300 * BallSpin.maxSlope + 0.001)
    }

    @Test func aBallWithoutSpinKeepsItsPath() {
        var velocity = CGVector(dx: 420, dy: 37)
        var spin: CGFloat = 0
        BallSpin.advance(velocity: &velocity, spin: &spin, baseSpeed: 420, ballTime: 0.5)
        #expect(velocity == CGVector(dx: 420, dy: 37))
    }

    // MARK: - Paddle motion

    @Test func paddleMotionFollowsASteadyStroke() {
        var motion = PaddleMotion()
        for _ in 0 ..< 30 {
            motion.record(verticalDistance: 5, deltaTime: 1.0 / 60, courtHeight: courtHeight)
        }
        #expect(abs(motion.verticalSpeed - 300) < 5)
        motion.reset()
        #expect(motion.verticalSpeed == 0)
    }

    @Test func aFingerLandingFarAwayIsNoStroke() {
        var motion = PaddleMotion()
        motion.record(verticalDistance: 300, deltaTime: 1.0 / 60, courtHeight: courtHeight)
        let spin = BallSpin.spin(forPaddleSpeed: motion.verticalSpeed, courtHeight: courtHeight)
        #expect(spin < BallSpin.spinShotThreshold)
    }

    // MARK: - The computer

    @Test func theComputerSpinsMoreOnHarderLevels() {
        #expect(Difficulty.easy.spinShare == 0)
        #expect(Difficulty.easy.spinShare < Difficulty.medium.spinShare)
        #expect(Difficulty.medium.spinShare < Difficulty.hard.spinShare)
        #expect(Difficulty.hard.spinShare <= 1)
    }

    // MARK: - Prediction

    private let court = CGRect(x: 0, y: 0, width: 852, height: 393)

    @Test func predictionWithoutSpinMatchesTheStraightLine() {
        let flight = BallFlight(position: CGPoint(x: 400, y: 150), velocity: CGVector(dx: -420, dy: 120))
        let straight = BallPrediction.height(
            atLine: 60, from: flight.position, velocity: flight.velocity, court: court, ballRadius: 10
        )
        #expect(BallPrediction.height(atLine: 60, for: flight, court: court, ballRadius: 10) == straight)
    }

    @Test func predictionFollowsTheCurve() {
        let flight = BallFlight(
            position: CGPoint(x: 700, y: 120),
            velocity: CGVector(dx: -420, dy: 0),
            spin: 1,
            baseSpeed: 420,
            speedMultiplier: 1
        )
        let curved = BallPrediction.height(atLine: 60, for: flight, court: court, ballRadius: 10)
        #expect((curved ?? 0) > 160)
    }

    /// Runs the ball frame by frame the way the scene does, and checks that
    /// the prediction lands where the ball actually crosses the line.
    @Test(arguments: [CGFloat(1), 1.6])
    func predictionAgreesWithTheScene(speedMultiplier: CGFloat) {
        let baseSpeed: CGFloat = 420
        let start = CGPoint(x: 760, y: 90)
        var velocity = CGVector(dx: -baseSpeed, dy: 140)
        var spin: CGFloat = 0.8
        let flight = BallFlight(
            position: start,
            velocity: CGVector(dx: velocity.dx * speedMultiplier, dy: velocity.dy * speedMultiplier),
            spin: spin,
            baseSpeed: baseSpeed,
            speedMultiplier: speedMultiplier
        )
        let lineX: CGFloat = 60
        let predicted = BallPrediction.height(atLine: lineX, for: flight, court: court, ballRadius: 10)

        var position = start
        var crossing: CGFloat?
        let deltaTime: CGFloat = 1.0 / 60
        while crossing == nil {
            let previous = position
            let ballTime = deltaTime * speedMultiplier
            BallSpin.advance(velocity: &velocity, spin: &spin, baseSpeed: baseSpeed, ballTime: ballTime)
            position.x += velocity.dx * deltaTime * speedMultiplier
            position.y += velocity.dy * deltaTime * speedMultiplier
            if position.y <= 10 || position.y >= court.maxY - 10 {
                velocity.dy *= -1
                spin = 0
                position.y = min(max(position.y, 10), court.maxY - 10)
            }
            if position.x <= lineX {
                let share = (previous.x - lineX) / (previous.x - position.x)
                crossing = previous.y + (position.y - previous.y) * share
            }
        }
        #expect(abs((predicted ?? 0) - (crossing ?? 0)) < 4)
    }
}
