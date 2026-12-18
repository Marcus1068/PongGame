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
}
