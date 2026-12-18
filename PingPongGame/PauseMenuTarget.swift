// PauseMenuTarget.swift
//
// What a controller can select while a match is paused: the Resume and End
// Match buttons in the middle of the screen and the toolbar buttons along the top.

import Foundation

/// A selectable item on the pause screen.
enum PauseMenuTarget: Hashable {
    case resume
    case endMatch
    case newMatch
    case replay
    case stats
    case about
    case settings

    /// The toolbar buttons from left to right. Replay only counts while a
    /// point is saved, since its button is disabled otherwise.
    static func toolbar(canReplay: Bool) -> [PauseMenuTarget] {
        canReplay ? [.newMatch, .replay, .stats, .about, .settings] : [.newMatch, .stats, .about, .settings]
    }

    /// The selection after a direction: down from Resume reaches End Match,
    /// up from Resume reaches the toolbar, left and right move along it, and
    /// down from the toolbar returns to Resume.
    static func moved(
        from current: PauseMenuTarget?,
        by command: GamepadMenuCommand,
        canReplay: Bool
    ) -> PauseMenuTarget {
        let toolbar = toolbar(canReplay: canReplay)
        guard let current, current == .resume || current == .endMatch || toolbar.contains(current) else {
            return .resume
        }
        switch (current, command) {
        case (.resume, .moveUp):
            return toolbar.first ?? .resume
        case (.resume, .moveDown):
            return .endMatch
        case (.resume, _):
            return .resume
        case (.endMatch, .moveUp):
            return .resume
        case (.endMatch, _):
            return .endMatch
        case (_, .moveDown):
            return .resume
        case (_, .moveLeft):
            return MenuNavigation.moved(from: current, by: -1, in: toolbar) ?? current
        case (_, .moveRight):
            return MenuNavigation.moved(from: current, by: 1, in: toolbar) ?? current
        default:
            return current
        }
    }
}
