// StartScreenTarget.swift
//
// What a controller can select on the start screen: the Settings button
// above, and the 1 Player, 2 Players and Endless cards side by side.

import Foundation

/// A selectable item on the start screen.
enum StartScreenTarget: Hashable {
    case settings
    case mode(GameMode)

    /// The item selected first, and after the first press without a selection.
    static let initial = StartScreenTarget.mode(.onePlayer)

    /// The cards from left to right.
    private static let cards: [StartScreenTarget] = [.mode(.onePlayer), .mode(.twoPlayers), .mode(.endless)]

    /// The selection after a direction, following the screen's layout: up
    /// and down move between Settings and the cards; left and right move
    /// along the cards.
    static func moved(from current: StartScreenTarget?, by command: GamepadMenuCommand) -> StartScreenTarget {
        guard let current else { return initial }
        switch command {
        case .moveUp:
            return .settings
        case .moveDown:
            return current == .settings ? initial : current
        case .moveLeft, .moveRight:
            guard let index = cards.firstIndex(of: current) else { return current }
            let step = command == .moveLeft ? -1 : 1
            return cards[min(max(index + step, 0), cards.count - 1)]
        case .activate, .back, .menu:
            return current
        }
    }
}
