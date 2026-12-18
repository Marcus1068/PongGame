// PaddleInputMath.swift
//
// Converts game controller readings into paddle movement. Kept free of the
// GameController framework so the mapping can be unit tested on any platform.

import CoreGraphics

/// Turns thumbstick and touch-surface values into paddle movement.
enum PaddleInputMath {
    /// Thumbstick deflection below this is treated as resting, so a stick that
    /// doesn't center perfectly doesn't make the paddle creep.
    static let stickDeadZone: Float = 0.15

    /// Paddle speed at full stick deflection, in court heights per second.
    static let stickCourtHeightsPerSecond: CGFloat = 1.6

    /// Paddle travel per unit of touch-surface movement, in court heights. The
    /// Siri Remote's surface spans -1...1, so a full swipe moves the paddle
    /// one and a half court heights.
    static let touchCourtHeightsPerUnit: CGFloat = 0.75

    /// Paddle travel per remote swipe or arrow-key press, in court heights.
    static let moveCommandCourtHeights: CGFloat = 0.12

    /// How fast a queued move-command nudge is played out, in court heights
    /// per second, so the paddle glides instead of jumping.
    static let moveCommandCourtHeightsPerSecond: CGFloat = 2.4

    /// Splits a queued nudge into this frame's movement and what remains,
    /// moving at most `maxStep` toward zero.
    static func drainPendingMovement(_ pending: CGFloat, maxStep: CGFloat) -> (movement: CGFloat, remaining: CGFloat) {
        let movement = min(max(pending, -maxStep), maxStep)
        return (movement, pending - movement)
    }

    /// Maps a raw stick value (-1...1) to -1...1, with the dead zone removed
    /// and the remaining range stretched so small pushes still respond smoothly.
    static func stickAxis(_ value: Float, deadZone: Float = stickDeadZone) -> CGFloat {
        let magnitude = abs(value)
        guard magnitude > deadZone else { return 0 }
        let scaled = min((magnitude - deadZone) / (1 - deadZone), 1)
        return CGFloat(value < 0 ? -scaled : scaled)
    }

    /// Direction from a pair of keys: 1 for up, -1 for down, 0 for neither or
    /// both, so pressing both keys doesn't favor one side.
    static func keyAxis(upPressed: Bool, downPressed: Bool) -> CGFloat {
        switch (upPressed, downPressed) {
        case (true, false): 1
        case (false, true): -1
        default: 0
        }
    }

    /// Direction from four keys, each axis from -1 to 1. Up and right are
    /// positive, as in the scene's coordinates.
    static func keyDirection(upPressed: Bool, downPressed: Bool, leftPressed: Bool, rightPressed: Bool) -> CGVector {
        CGVector(
            dx: keyAxis(upPressed: rightPressed, downPressed: leftPressed),
            dy: keyAxis(upPressed: upPressed, downPressed: downPressed)
        )
    }

    /// Paddle movement for one frame of stick input.
    static func stickMovement(axis: CGFloat, courtHeight: CGFloat, deltaTime: CGFloat) -> CGFloat {
        axis * stickCourtHeightsPerSecond * courtHeight * deltaTime
    }

    /// Paddle movement for one frame of stick input on both axes. Sideways
    /// movement uses the same speed as up and down.
    static func stickMovement(axis: CGVector, courtHeight: CGFloat, deltaTime: CGFloat) -> CGVector {
        CGVector(
            dx: stickMovement(axis: axis.dx, courtHeight: courtHeight, deltaTime: deltaTime),
            dy: stickMovement(axis: axis.dy, courtHeight: courtHeight, deltaTime: deltaTime)
        )
    }

    /// Paddle movement for a change in touch position on the remote.
    static func touchMovement(delta: Float, courtHeight: CGFloat) -> CGFloat {
        CGFloat(delta) * touchCourtHeightsPerUnit * courtHeight
    }

    /// Paddle movement for a change in touch position on the remote, on both axes.
    static func touchMovement(delta: SIMD2<Float>, courtHeight: CGFloat) -> CGVector {
        CGVector(
            dx: touchMovement(delta: delta.x, courtHeight: courtHeight),
            dy: touchMovement(delta: delta.y, courtHeight: courtHeight)
        )
    }
}
