// WinnerTarget.swift
//
// What a controller can select on the winner screen.

import Foundation

/// A selectable button on the winner screen.
enum WinnerTarget: Hashable {
    case playAgain
    case stats
    case replay

    /// The buttons in reading order; Replay Last Point only appears while a
    /// point is saved.
    static func items(canReplay: Bool) -> [WinnerTarget] {
        canReplay ? [.playAgain, .stats, .replay] : [.playAgain, .stats]
    }
}
