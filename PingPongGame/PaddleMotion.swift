// PaddleMotion.swift
//
// Follows how fast a paddle moves up and down, smoothed over a few frames, so
// the spin of a hit depends on the stroke rather than on one jittery frame.

import CoreGraphics
import Foundation

/// The smoothed vertical speed of one paddle.
struct PaddleMotion {
    /// Seconds over which single frames are smoothed out.
    static let smoothingTime: CGFloat = 0.06

    /// Fastest a single frame may count, in court heights per second. A
    /// finger that lands far from the paddle moves it in one jump, which is
    /// not a stroke.
    static let maxSampleSpeed: CGFloat = 2

    /// Smoothed vertical speed in points per second; positive is upward.
    private(set) var verticalSpeed: CGFloat = 0

    /// Takes in one frame in which the paddle moved `distance` points
    /// vertically during `deltaTime` seconds, on a court `courtHeight` high.
    mutating func record(verticalDistance distance: CGFloat, deltaTime: CGFloat, courtHeight: CGFloat) {
        guard deltaTime > 0 else { return }
        let limit = Self.maxSampleSpeed * courtHeight
        let sample = min(max(distance / deltaTime, -limit), limit)
        let blend = 1 - CGFloat(exp(-Double(deltaTime / Self.smoothingTime)))
        verticalSpeed += (sample - verticalSpeed) * blend
    }

    /// Forgets the past movement, as when a paddle is put back for a serve.
    mutating func reset() {
        verticalSpeed = 0
    }
}
