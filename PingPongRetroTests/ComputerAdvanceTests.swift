//
//  ComputerAdvanceTests.swift
//  PingPongRetroTests
//
//  Unit tests for how far toward the net the computer moves with free
//  movement on, per difficulty and play style.
//

import CoreGraphics
import Testing
@testable import PingPongRetro

@MainActor
struct ComputerAdvanceTests {
    /// A 900×400 court; the computer's zone runs from its baseline at x 30
    /// to x 330, short of the net at 450.
    private let court = CGRect(x: 0, y: 0, width: 900, height: 400)
    private let zone: ClosedRange<CGFloat> = 30 ... 330

    private func situation(
        ball: CGPoint = CGPoint(x: 600, y: 200),
        velocity: CGVector,
        paddle: CGPoint = CGPoint(x: 30, y: 200),
        verticalSpeed: CGFloat = 300,
        playerShare: CGFloat = 0
    ) -> ComputerAdvanceSituation {
        ComputerAdvanceSituation(
            ball: ball,
            ballVelocity: velocity,
            court: court,
            ballRadius: 10,
            paddle: paddle,
            paddleSize: CGSize(width: 16, height: 80),
            verticalSpeed: verticalSpeed,
            playerAdvanceShare: playerShare
        )
    }

    private func planner(_ difficulty: Difficulty, _ style: AIStyle = .aggressive) -> ComputerAdvance {
        ComputerAdvance(zone: zone, difficulty: difficulty, style: style)
    }

    // MARK: - Ball traveling away

    @Test(arguments: Difficulty.allCases)
    func ballMovingAwayTakesUpTheForwardPosition(difficulty: Difficulty) {
        let advance = planner(difficulty)
        let share = advance.targetShare(in: situation(velocity: CGVector(dx: 400, dy: 0)))
        #expect(abs(share - difficulty.maxAdvanceShare) < 0.001)
    }

    @Test func harderLevelsGoFurtherForward() {
        let shares = Difficulty.allCases.map { planner($0, .balanced).maxShare }
        #expect(shares == shares.sorted())
        #expect(Set(shares).count == shares.count)
    }

    @Test func defensiveStaysBehindAggressive() {
        for difficulty in Difficulty.allCases {
            #expect(planner(difficulty, .defensive).maxShare < planner(difficulty, .balanced).maxShare)
            #expect(planner(difficulty, .balanced).maxShare < planner(difficulty, .aggressive).maxShare)
        }
    }

    @Test func forwardPositionNeverPassesTheZone() {
        for difficulty in Difficulty.allCases {
            for style in AIStyle.allCases {
                let advance = planner(difficulty, style)
                let away = situation(velocity: CGVector(dx: 400, dy: 0), playerShare: 1)
                let targetX = advance.targetX(in: away)
                #expect(zone.contains(targetX))
            }
        }
    }

    @Test func mirrorCopiesHowFarForwardThePlayerIs() {
        let advance = planner(.hard, .mirror)
        let share = advance.targetShare(in: situation(velocity: CGVector(dx: 400, dy: 0), playerShare: 0.4))
        #expect(abs(share - 0.4) < 0.001)
    }

    @Test func mirrorOnEasyCopiesOnlyUpToItsLimit() {
        let advance = planner(.easy, .mirror)
        let share = advance.targetShare(in: situation(velocity: CGVector(dx: 400, dy: 0), playerShare: 1))
        #expect(abs(share - Difficulty.easy.maxAdvanceShare) < 0.001)
    }

    // MARK: - Ball coming back

    @Test func easyHoldsItsPositionWhenTheBallComes() {
        let advance = planner(.easy)
        let forward = CGPoint(x: advance.position(forShare: 0.3), y: 200)
        let steep = situation(velocity: CGVector(dx: -400, dy: 400), paddle: forward)
        #expect(abs(advance.targetShare(in: steep) - 0.3) < 0.001)
    }

    @Test func mediumBacksOffFromASteepBall() {
        let advance = planner(.medium, .balanced)
        let forward = CGPoint(x: advance.position(forShare: advance.maxShare), y: 200)
        let flat = advance.targetShare(in: situation(velocity: CGVector(dx: -400, dy: 0), paddle: forward))
        let steep = advance.targetShare(in: situation(velocity: CGVector(dx: -400, dy: 300), paddle: forward))
        #expect(abs(flat - advance.maxShare) < 0.001)
        #expect(steep < flat * 0.5)
    }

    @Test func mediumNeverStepsForwardWhileTheBallComes() {
        let advance = planner(.medium, .balanced)
        let share = advance.targetShare(in: situation(velocity: CGVector(dx: -400, dy: 0)))
        #expect(share == 0)
    }

    @Test func aggressiveBacksOffLessThanBalanced() {
        let aggressive = planner(.medium, .aggressive)
        let balanced = planner(.medium, .balanced)
        let velocity = CGVector(dx: -400, dy: 300)
        let aggressiveShare = aggressive.targetShare(in: situation(
            velocity: velocity,
            paddle: CGPoint(x: aggressive.position(forShare: 1), y: 200)
        ))
        let balancedShare = balanced.targetShare(in: situation(
            velocity: velocity,
            paddle: CGPoint(x: balanced.position(forShare: 1), y: 200)
        ))
        #expect(aggressiveShare / aggressive.maxShare > balancedShare / balanced.maxShare)
    }

    @Test func hardStaysForwardForABallItCanReach() {
        let advance = planner(.hard)
        let forward = CGPoint(x: advance.position(forShare: 1), y: 200)
        let share = advance.targetShare(in: situation(velocity: CGVector(dx: -400, dy: 0), paddle: forward))
        #expect(abs(share - 1) < 0.001)
    }

    @Test func hardBacksOffJustFarEnoughForAFarAwayBall() {
        let advance = planner(.hard)
        // The ball heads for the top corner while the paddle waits low down.
        let incoming = situation(
            ball: CGPoint(x: 600, y: 350),
            velocity: CGVector(dx: -500, dy: 0),
            paddle: CGPoint(x: advance.position(forShare: 1), y: 60),
            verticalSpeed: 300
        )
        let share = advance.targetShare(in: incoming)
        #expect(share > 0)
        #expect(share < 1)
        #expect(advance.canReach(fromShare: share, in: incoming))
        #expect(!advance.canReach(fromShare: 1, in: incoming))
    }

    @Test func hardGoesBackToTheBaselineWhenNothingReaches() {
        let advance = planner(.hard)
        let hopeless = situation(
            ball: CGPoint(x: 400, y: 380),
            velocity: CGVector(dx: -1500, dy: 0),
            paddle: CGPoint(x: advance.position(forShare: 1), y: 20)
        )
        #expect(advance.targetShare(in: hopeless) == 0)
    }

    // MARK: - Balance

    /// Plays many random incoming shots against each difficulty at its own
    /// up-and-down speed, standing where it chooses to, and counts how many
    /// it can still reach. Harder levels must reach more; moving forward must
    /// not make Easy stronger than from its baseline, and Hard must reach
    /// every ball its baseline would reach too.
    @Test func harderLevelsReachMoreIncomingShots() {
        var generator = SeededGenerator(seed: 42)
        var reached: [Difficulty: Int] = [:]
        var reachedFromBaseline: [Difficulty: Int] = [:]

        for _ in 0 ..< 400 {
            let ball = CGPoint(x: 600, y: CGFloat.random(in: 20 ... 380, using: &generator))
            let velocity = CGVector(
                dx: -CGFloat.random(in: 350 ... 900, using: &generator),
                dy: CGFloat.random(in: -500 ... 500, using: &generator)
            )
            let paddleY = CGFloat.random(in: 40 ... 360, using: &generator)

            for difficulty in Difficulty.allCases {
                let advance = planner(difficulty)
                let speed = difficulty.trackingSpeed
                let baseline = situation(
                    ball: ball,
                    velocity: velocity,
                    paddle: CGPoint(x: zone.lowerBound, y: paddleY),
                    verticalSpeed: speed
                )
                if advance.canReach(fromShare: 0, in: baseline) {
                    reachedFromBaseline[difficulty, default: 0] += 1
                }

                // Where it stood when the ball turned around.
                let standing = CGPoint(x: advance.position(forShare: advance.maxShare), y: paddleY)
                let incoming = situation(ball: ball, velocity: velocity, paddle: standing, verticalSpeed: speed)
                if advance.canReach(fromShare: advance.targetShare(in: incoming), in: incoming) {
                    reached[difficulty, default: 0] += 1
                }
            }
        }

        let easy = reached[.easy, default: 0]
        let medium = reached[.medium, default: 0]
        let hard = reached[.hard, default: 0]
        #expect(easy < medium)
        #expect(medium < hard)
        #expect(easy <= reachedFromBaseline[.easy, default: 0])
        #expect(hard >= reachedFromBaseline[.hard, default: 0])
    }
}
