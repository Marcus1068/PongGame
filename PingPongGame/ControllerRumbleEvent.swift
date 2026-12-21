// ControllerRumbleEvent.swift
//
// The match events a game controller vibrates for, and how each one feels.

import Foundation

/// A moment in the match that a controller with haptics answers with a vibration.
enum ControllerRumbleEvent: CaseIterable {
    /// The controller's paddle returned the ball.
    case paddleHit
    /// The ball bounced off the top or bottom wall.
    case wallBounce
    /// The rally became faster.
    case speedBoost
    /// The controller's side lost the point.
    case pointLost

    /// Strength from 0 to 1.
    var intensity: Float {
        switch self {
        case .paddleHit: 0.7
        case .wallBounce: 0.3
        case .speedBoost: 1
        case .pointLost: 0.8
        }
    }

    /// From a dull thud at 0 to a crisp tap at 1.
    var sharpness: Float {
        switch self {
        case .paddleHit: 0.6
        case .wallBounce: 0.4
        case .speedBoost: 0.8
        case .pointLost: 0.2
        }
    }

    /// Length of the vibration in seconds; 0 plays a single short tap.
    var duration: TimeInterval {
        switch self {
        case .paddleHit, .wallBounce: 0
        case .speedBoost: 0.18
        case .pointLost: 0.35
        }
    }
}
