// PaddleInputTests.swift
//
// Checks how controller readings turn into paddle movement on Apple TV.

import CoreGraphics
import Testing
@testable import PingPongRetro

struct PaddleInputTests {
    @Test func smallStickDeflectionIsIgnored() {
        #expect(PaddleInputMath.stickAxis(0.1) == 0)
        #expect(PaddleInputMath.stickAxis(-0.15) == 0)
    }

    @Test func stickRangeIsStretchedPastTheDeadZone() {
        #expect(PaddleInputMath.stickAxis(1) == 1)
        #expect(PaddleInputMath.stickAxis(-1) == -1)
        let halfway = PaddleInputMath.stickAxis(0.575)
        #expect(abs(halfway - 0.5) < 0.001)
    }

    @Test func stickMovementScalesWithCourtAndTime() {
        let movement = PaddleInputMath.stickMovement(axis: 1, courtHeight: 1000, deltaTime: 0.5)
        #expect(abs(movement - 800) < 0.001)
    }

    @Test func queuedNudgeIsPlayedOutInLimitedSteps() {
        let first = PaddleInputMath.drainPendingMovement(50, maxStep: 20)
        #expect(first.movement == 20)
        #expect(first.remaining == 30)
        let downward = PaddleInputMath.drainPendingMovement(-5, maxStep: 20)
        #expect(downward.movement == -5)
        #expect(downward.remaining == 0)
    }

    @Test func keysMapToDirections() {
        #expect(PaddleInputMath.keyAxis(upPressed: true, downPressed: false) == 1)
        #expect(PaddleInputMath.keyAxis(upPressed: false, downPressed: true) == -1)
        #expect(PaddleInputMath.keyAxis(upPressed: false, downPressed: false) == 0)
        #expect(PaddleInputMath.keyAxis(upPressed: true, downPressed: true) == 0)
    }

    @Test func firstTouchDoesNotMoveThePaddle() {
        var tracker = TouchSurfaceTracker()
        #expect(tracker.movement(isTouching: true, positionY: 0.8) == 0)
    }

    @Test func thumbMovementIsReportedRelativeToTheLastReading() {
        var tracker = TouchSurfaceTracker()
        _ = tracker.movement(isTouching: true, positionY: 0.2)
        #expect(abs(tracker.movement(isTouching: true, positionY: 0.5) - 0.3) < 0.0001)
        #expect(abs(tracker.movement(isTouching: true, positionY: 0.4) + 0.1) < 0.0001)
    }

    @Test func liftingTheThumbStartsANewTouch() {
        var tracker = TouchSurfaceTracker()
        _ = tracker.movement(isTouching: true, positionY: -0.6)
        #expect(tracker.movement(isTouching: false, positionY: 0) == 0)
        // Landing elsewhere must not count as a jump from the old position.
        #expect(tracker.movement(isTouching: true, positionY: 0.9) == 0)
    }

    @Test func touchMovementIsAFractionOfTheCourtHeight() {
        #expect(abs(PaddleInputMath.touchMovement(delta: 0.4, courtHeight: 1000) - 300) < 0.001)
    }
}
