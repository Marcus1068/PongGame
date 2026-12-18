// GamepadMenuCommand.swift
//
// The few things a game controller can ask of a menu screen, following Apple's
// button conventions: the D-pad or left stick moves the selection, A activates,
// B goes back, and Menu opens settings or pauses.

import Foundation

/// One menu action read from a game controller.
enum GamepadMenuCommand: CaseIterable, Hashable {
    case moveUp
    case moveDown
    case moveLeft
    case moveRight
    case activate
    case back
    case menu

    /// Whether holding the input keeps repeating the command, like a held
    /// arrow key. Only directions repeat; buttons act once per press.
    var repeatsWhileHeld: Bool {
        switch self {
        case .moveUp, .moveDown, .moveLeft, .moveRight: true
        case .activate, .back, .menu: false
        }
    }
}
