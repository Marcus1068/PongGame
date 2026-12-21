// StartScreenTarget.swift
//
// What a controller can select on the start screen: the Settings button
// above (with Quit to its right on the Mac), and the 1 Player, 2 Players and
// Endless cards side by side.

import Foundation

/// A selectable item on the start screen.
enum StartScreenTarget: Hashable {
    case settings
    /// Quit, to the right of Settings; only on the Mac.
    case quit
    case mode(GameMode)

    /// Whether the start screen has a Quit button.
    #if os(macOS)
    static let hasQuit = true
    #else
    static let hasQuit = false
    #endif

    /// The item selected first, and after the first press without a selection.
    static let initial = StartScreenTarget.mode(.onePlayer)

    /// The cards from left to right.
    private static let cards: [StartScreenTarget] = [.mode(.onePlayer), .mode(.twoPlayers), .mode(.endless)]

    /// The selection after a direction, following the screen's layout: up
    /// and down move between the top buttons and the cards; left and right
    /// move along the cards, or between Settings and Quit.
    static func moved(
        from current: StartScreenTarget?,
        by command: GamepadMenuCommand,
        hasQuit: Bool = hasQuit
    ) -> StartScreenTarget {
        guard let current else { return initial }
        switch command {
        case .moveUp:
            return current == .quit ? .quit : .settings
        case .moveDown:
            return current == .settings || current == .quit ? initial : current
        case .moveRight where current == .settings:
            return hasQuit ? .quit : .settings
        case .moveLeft where current == .quit:
            return .settings
        case .moveLeft, .moveRight:
            guard let index = cards.firstIndex(of: current) else { return current }
            let step = command == .moveLeft ? -1 : 1
            return cards[min(max(index + step, 0), cards.count - 1)]
        case .activate, .back, .menu:
            return current
        }
    }
}
