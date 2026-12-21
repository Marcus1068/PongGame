// WinnerTarget.swift
//
// What a controller can select on the winner screen.

import Foundation

/// A selectable button on the winner screen.
enum WinnerTarget: Hashable {
    case playAgain
    /// Back to the start screen; only after an Endless run, where Play Again
    /// starts the next run instead.
    case changeMode
    case stats
    case replay

    /// The buttons in reading order. Change Mode only appears after an
    /// Endless run, Replay Last Point only while a point is saved.
    static func items(canReplay: Bool, isEndless: Bool = false) -> [WinnerTarget] {
        var items: [WinnerTarget] = isEndless ? [.playAgain, .changeMode, .stats] : [.playAgain, .stats]
        if canReplay { items.append(.replay) }
        return items
    }
}
