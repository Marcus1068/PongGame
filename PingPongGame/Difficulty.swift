// Difficulty.swift
//
// AI difficulty presets.

import Foundation
import SwiftUI

/// Difficulty presets that tune how quickly and accurately the AI tracks the ball.
enum Difficulty: String, CaseIterable, Codable, Identifiable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy: String(localized: "Easy")
        case .medium: String(localized: "Medium")
        case .hard: String(localized: "Hard")
        }
    }

    var localizedTitle: LocalizedStringKey {
        LocalizedStringKey(rawValue)
    }

    /// Base movement speed the AI paddle can use when following the ball.
    var trackingSpeed: CGFloat {
        switch self {
        case .easy: 220
        case .medium: 310
        case .hard: 430
        }
    }

    /// Multiplier applied to the AI's reaction quality for this difficulty.
    var reactionBias: CGFloat {
        switch self {
        case .easy: 0.78
        case .medium: 0.9
        case .hard: 1.02
        }
    }

    /// How much of its paddle movement the computer turns into spin. Easy
    /// plays every ball straight.
    var spinShare: CGFloat {
        switch self {
        case .easy: 0
        case .medium: 0.35
        case .hard: 0.6
        }
    }

    // MARK: - Free Movement

    /// How far toward the net the computer may go with free movement on, as a
    /// share of its zone. The play style scales it further.
    var maxAdvanceShare: CGFloat {
        switch self {
        case .easy: 0.3
        case .medium: 0.6
        case .hard: 1
        }
    }

    /// Sideways speed as a share of `trackingSpeed`.
    var horizontalSpeedFactor: CGFloat {
        switch self {
        case .easy: 0.5
        case .medium: 0.7
        case .hard: 0.9
        }
    }

    /// How the computer judges an incoming ball when it has moved forward.
    var approachReading: AIApproachReading {
        switch self {
        case .easy: .holds
        case .medium: .retreatsWhenSteep
        case .hard: .checksReach
        }
    }
}
