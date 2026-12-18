// GamepadMenuEvent.swift
//
// A menu command together with a running number, so that pressing the same
// button twice still counts as a change for views that watch the latest event.

import Foundation

/// One delivered menu command.
struct GamepadMenuEvent: Equatable {
    let command: GamepadMenuCommand
    /// Increases with every event, which makes repeated commands distinct.
    let serial: Int
}
