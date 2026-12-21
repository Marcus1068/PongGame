// StartScreenTarget.swift
//
// What a controller can select on the start screen: the Settings button
// above, the two match cards side by side, and the Endless card below them.

import Foundation

/// A selectable item on the start screen.
enum StartScreenTarget: Hashable {
    case settings
    case mode(GameMode)

    /// The item selected first, and after the first press without a selection.
    static let initial = StartScreenTarget.mode(.onePlayer)

    /// The selection after a direction, following the screen's layout: up
    /// and down move between Settings, the match cards and Endless; left and
    /// right switch between the match cards.
    static func moved(from current: StartScreenTarget?, by command: GamepadMenuCommand) -> StartScreenTarget {
        guard let current else { return initial }
        let isMatchCard = current == .mode(.onePlayer) || current == .mode(.twoPlayers)
        switch command {
        case .moveUp:
            if current == .mode(.endless) { return initial }
            return .settings
        case .moveDown:
            if current == .settings { return initial }
            return .mode(.endless)
        case .moveLeft: return isMatchCard ? .mode(.onePlayer) : current
        case .moveRight: return isMatchCard ? .mode(.twoPlayers) : current
        case .activate, .back, .menu: return current
        }
    }
}
