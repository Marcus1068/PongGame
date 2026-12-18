// AIStyle.swift
//
// AI play style presets.

import Foundation

/// High-level AI behavior presets that shape how the computer approaches rallies.
enum AIStyle: String, CaseIterable, Codable, Identifiable {
    case balanced
    case defensive
    case aggressive
    case mirror

    var id: String { rawValue }

    /// With free movement on, how much of the difficulty's forward range this
    /// style uses. Mirror copies the player's distance instead while the ball
    /// travels away, and uses this share once the ball comes back.
    var advanceFactor: CGFloat {
        switch self {
        case .defensive: 0.3
        case .balanced, .mirror: 0.7
        case .aggressive: 1
        }
    }

    /// How strongly this style backs off from a steep incoming ball, where
    /// the difficulty makes it do so. Aggressive holds its ground more.
    var retreatFactor: CGFloat {
        self == .aggressive ? 0.5 : 1
    }

    var title: String {
        switch self {
        case .balanced: String(localized: "Balanced")
        case .defensive: String(localized: "Defensive")
        case .aggressive: String(localized: "Aggressive")
        case .mirror: String(localized: "Mirror")
        }
    }
}
