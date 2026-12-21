// OptionsGamepadItem+Display.swift
//
// Names, explanations and current values of the Settings rows, for screens
// that show each setting as one selectable row, like the Apple TV settings.

import Foundation

extension OptionsGamepadItem {
    /// The row's name.
    var title: String {
        switch self {
        case .theme: String(localized: "Theme")
        case .courtBackground: String(localized: .courtBackgroundTitle)
        case .haptics: String(localized: "Enable Haptics")
        case .fullScreen: String(localized: .fullScreenTitle)
        case .endScore: String(localized: "End Score")
        case .matchDuration: String(localized: "Match Duration")
        case .speedBoosts: String(localized: "Rally Speed Boosts")
        case .winByTwo: String(localized: .winByTwoTitle)
        case .difficulty: String(localized: "Difficulty")
        case .aiStyle: String(localized: "AI Style")
        case .ballSpeed: String(localized: "Base Ball Speed")
        case .freeMovement: String(localized: .freeMovementTitle)
        case .powerUp(let powerUp): powerUp.title
        case .sound: String(localized: "Sound Effects")
        case .volume: String(localized: "Volume")
        case .music: String(localized: .musicTitle)
        case .musicVolume: String(localized: .musicVolumeTitle)
        }
    }

    /// A line explaining the setting, where it needs one.
    func subtitle(in gameState: GameState) -> String? {
        switch self {
        case .theme: gameState.visualTheme.detail
        case .courtBackground: gameState.courtBackground.detail
        case .powerUp(let powerUp): powerUp.detail
        default: fixedSubtitle
        }
    }

    /// The explanation of a setting whose text doesn't depend on its value.
    private var fixedSubtitle: String? {
        switch self {
        case .haptics: String(localized: "Use tactile feedback on supported devices.")
        case .speedBoosts: String(localized: "Increase rally intensity every few alternating hits.")
        case .winByTwo: String(localized: .winByTwoDetail)
        case .ballSpeed: String(localized: "Sets the baseline pace before boosts and power-ups kick in.")
        case .freeMovement: String(localized: .freeMovementDetail)
        case .sound: String(localized: "Enable synthesized paddle hits, wall bounces, and celebration sounds.")
        case .music: String(localized: .musicDetail)
        default: nil
        }
    }

    /// The current value as shown in the row.
    func value(in gameState: GameState) -> String {
        if let isOn = OptionsGamepadControl.isSwitchOn(self, in: gameState) {
            return isOn ? String(localized: "On") : String(localized: "Off")
        }
        switch self {
        case .theme: return gameState.visualTheme.title
        case .courtBackground: return gameState.courtBackground.title
        case .endScore: return gameState.maxScore.formatted()
        case .matchDuration: return gameState.matchDuration.title
        case .difficulty: return gameState.difficulty.title
        case .aiStyle: return gameState.aiStyle.title
        case .ballSpeed:
            let speed = gameState.ballSpeed.formatted(.number.precision(.fractionLength(1)))
            return String(localized: "\(speed)x")
        case .volume, .musicVolume:
            let volume = self == .volume ? gameState.soundVolume : gameState.musicVolume
            return volume.formatted(.percent.precision(.fractionLength(0)))
        default: return ""
        }
    }
}

extension OptionsGamepadItem.Section {
    /// The section's heading.
    var title: String {
        switch self {
        case .visuals: String(localized: "Visuals")
        case .matchRules: String(localized: "Match Rules")
        case .gameplay: String(localized: "Gameplay")
        case .powerUps: String(localized: "Power-Ups")
        case .audio: String(localized: "Audio")
        }
    }
}
