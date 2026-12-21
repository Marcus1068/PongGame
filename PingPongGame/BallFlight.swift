// BallFlight.swift
//
// Everything about a moving ball that decides where it goes next, as the
// computer's ball prediction needs it.

import CoreGraphics

/// A moving ball: where it is, how fast it goes and how it spins.
struct BallFlight {
    /// The ball's center.
    var position: CGPoint
    /// The ball's velocity in points per second, including speed boosts and
    /// slow motion.
    var velocity: CGVector
    /// The ball's spin, -1...1.
    var spin: CGFloat = 0
    /// The court's unboosted ball speed, which sets how strongly spin curves.
    var baseSpeed: CGFloat = 0
    /// How much faster than unboosted the ball moves right now.
    var speedMultiplier: CGFloat = 1
}
