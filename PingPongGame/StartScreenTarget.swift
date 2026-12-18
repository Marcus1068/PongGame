// StartScreenTarget.swift
//
// What a controller can select on the start screen: the Settings button above
// and the two mode cards side by side below it.

import Foundation

/// A selectable item on the start screen.
enum StartScreenTarget: Hashable {
    case settings
    case mode(GameMode)

    /// The item selected first, and after the first press without a selection.
    static let initial = StartScreenTarget.mode(.onePlayer)

    /// The selection after a direction, following the screen's layout: up
    /// reaches Settings, down returns to the cards, left and right switch cards.
    static func moved(from current: StartScreenTarget?, by command: GamepadMenuCommand) -> StartScreenTarget {
        guard let current else { return initial }
        switch command {
        case .moveUp: return .settings
        case .moveDown: return current == .settings ? initial : current
        case .moveLeft: return current == .settings ? current : .mode(.onePlayer)
        case .moveRight: return current == .settings ? current : .mode(.twoPlayers)
        case .activate, .back, .menu: return current
        }
    }
}
