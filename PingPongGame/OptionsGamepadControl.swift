// OptionsGamepadControl.swift
//
// Changes settings with a controller: up and down pick a row, left and right
// change its value, and A flips a switch or moves a choice to the next value.

import Foundation

enum OptionsGamepadControl {
    /// The end scores offered on the Settings screen.
    static let endScores = [3, 5, 7, 10, 15, 21]
    /// Range and step of the base ball speed.
    static let ballSpeedRange = 0.5 ... 2.0
    static let ballSpeedStep = 0.1
    /// Step of the volume, which ranges from 0 to 1.
    static let volumeStep = 0.1

    /// The rows in screen order. Full screen only exists on the Mac, and each
    /// volume is skipped while its sound is off, since its slider is disabled.
    /// Haptics shows everywhere: it also switches game controller vibration.
    static func items(for gameState: GameState) -> [OptionsGamepadItem] {
        var items: [OptionsGamepadItem] = [.theme, .courtBackground, .haptics]
        #if os(macOS)
        items.append(.fullScreen)
        #endif
        items += [.endScore, .matchDuration, .speedBoosts, .winByTwo]
        items += [.difficulty, .aiStyle, .ballSpeed, .freeMovement]
        items += PowerUpType.allCases.map(OptionsGamepadItem.powerUp)
        items.append(.sound)
        if gameState.isSoundEnabled {
            items.append(.volume)
        }
        items.append(.music)
        if gameState.isMusicEnabled {
            items.append(.musicVolume)
        }
        return items
    }

    /// Moves a value one step left (`step` < 0) or right (`step` > 0). A switch
    /// turns off to the left and on to the right. Full screen belongs to the
    /// window, so the screen handles it itself.
    static func adjust(_ item: OptionsGamepadItem, by step: Int, in gameState: GameState) {
        if isSwitchOn(item, in: gameState) != nil {
            setSwitch(item, to: step > 0, in: gameState)
            return
        }
        switch item {
        case .ballSpeed:
            let change = Double(step) * ballSpeedStep
            gameState.ballSpeed = ValueStepper.stepped(gameState.ballSpeed, by: change, in: ballSpeedRange)
        case .volume:
            let change = Double(step) * volumeStep
            gameState.soundVolume = ValueStepper.stepped(gameState.soundVolume, by: change, in: 0 ... 1)
        case .musicVolume:
            let change = Double(step) * volumeStep
            gameState.musicVolume = ValueStepper.stepped(gameState.musicVolume, by: change, in: 0 ... 1)
        default:
            stepChoice(item, by: step, wrapping: false, in: gameState)
        }
    }

    /// Flips a switch, or moves a choice to its next value and from the last
    /// back to the first. Sliders ignore A, since they have no next value.
    static func activate(_ item: OptionsGamepadItem, in gameState: GameState) {
        if let isOn = isSwitchOn(item, in: gameState) {
            setSwitch(item, to: !isOn, in: gameState)
        } else {
            stepChoice(item, by: 1, wrapping: true, in: gameState)
        }
    }

    /// The state of a switch row, or `nil` for rows that aren't switches.
    static func isSwitchOn(_ item: OptionsGamepadItem, in gameState: GameState) -> Bool? {
        switch item {
        case .haptics: gameState.isHapticsEnabled
        case .speedBoosts: gameState.isSpeedBoostEnabled
        case .winByTwo: gameState.isWinByTwoEnabled
        case .freeMovement: gameState.isFreeMovementEnabled
        case .powerUp(let powerUp): gameState.enabledPowerUps.contains(powerUp)
        case .sound: gameState.isSoundEnabled
        case .music: gameState.isMusicEnabled
        default: nil
        }
    }

    private static func setSwitch(_ item: OptionsGamepadItem, to isOn: Bool, in gameState: GameState) {
        switch item {
        case .haptics: gameState.isHapticsEnabled = isOn
        case .speedBoosts: gameState.isSpeedBoostEnabled = isOn
        case .winByTwo: gameState.isWinByTwoEnabled = isOn
        case .freeMovement: gameState.isFreeMovementEnabled = isOn
        case .powerUp(let powerUp): setPowerUp(powerUp, enabled: isOn, in: gameState)
        case .sound: gameState.isSoundEnabled = isOn
        case .music: gameState.isMusicEnabled = isOn
        default: break
        }
    }

    /// Moves a choice row to a neighboring value; other rows are left alone.
    private static func stepChoice(_ item: OptionsGamepadItem, by step: Int, wrapping: Bool, in gameState: GameState) {
        func next<Value: Equatable>(_ value: Value, in values: [Value]) -> Value {
            MenuNavigation.stepped(value, by: step, in: values, wrapping: wrapping)
        }
        switch item {
        case .theme: gameState.visualTheme = next(gameState.visualTheme, in: VisualTheme.allCases)
        case .courtBackground:
            gameState.courtBackground = next(gameState.courtBackground, in: CourtBackground.allCases)
        case .endScore: gameState.maxScore = next(gameState.maxScore, in: endScores)
        case .matchDuration: gameState.matchDuration = next(gameState.matchDuration, in: MatchDuration.allCases)
        case .difficulty: gameState.difficulty = next(gameState.difficulty, in: Difficulty.allCases)
        case .aiStyle: gameState.aiStyle = next(gameState.aiStyle, in: AIStyle.allCases)
        default: break
        }
    }

    private static func setPowerUp(_ powerUp: PowerUpType, enabled: Bool, in gameState: GameState) {
        if enabled {
            gameState.enabledPowerUps.insert(powerUp)
        } else {
            gameState.enabledPowerUps.remove(powerUp)
        }
    }
}
