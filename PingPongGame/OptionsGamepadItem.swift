// OptionsGamepadItem.swift
//
// The settings a controller can select on the Settings screen, one per row.

import Foundation

/// A selectable row on the Settings screen.
enum OptionsGamepadItem: Hashable {
    case theme
    case courtBackground
    case haptics
    case fullScreen
    case endScore
    case matchDuration
    case speedBoosts
    case winByTwo
    case difficulty
    case aiStyle
    case ballSpeed
    case freeMovement
    case powerUp(PowerUpType)
    case sound
    case volume
    case music
    case musicVolume
}

extension OptionsGamepadItem {
    /// The cards of the Settings screen, used to scroll the selected row's
    /// card into view.
    /// Nonisolated and sendable, as `ScrollPosition` requires of its ids.
    nonisolated enum Section: Hashable, Sendable {
        case visuals
        case matchRules
        case gameplay
        case powerUps
        case audio
    }

    /// The card this row sits in.
    var section: Section {
        switch self {
        case .theme, .courtBackground, .haptics, .fullScreen: .visuals
        case .endScore, .matchDuration, .speedBoosts, .winByTwo: .matchRules
        case .difficulty, .aiStyle, .ballSpeed, .freeMovement: .gameplay
        case .powerUp: .powerUps
        case .sound, .volume, .music, .musicVolume: .audio
        }
    }
}
